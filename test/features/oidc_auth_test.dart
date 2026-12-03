import 'dart:convert';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/auth/data/oidc_auth.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scripted Keycloak: records requests, answers tokens or throws.
class _FakeAppAuth implements FlutterAppAuth {
  Object? authorizeResult;
  Object? tokenResult;
  final requests = <Object>[];
  int endSessions = 0;

  @override
  Future<AuthorizationTokenResponse> authorizeAndExchangeCode(AuthorizationTokenRequest request) async {
    requests.add(request);
    final r = authorizeResult;
    if (r is Exception) throw r;
    return r as AuthorizationTokenResponse;
  }

  @override
  Future<TokenResponse> token(TokenRequest request) async {
    requests.add(request);
    final r = tokenResult;
    if (r is Exception) throw r;
    return r as TokenResponse;
  }

  @override
  Future<EndSessionResponse> endSession(EndSessionRequest request) async {
    requests.add(request);
    endSessions++;
    return EndSessionResponse(null);
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

AuthorizationTokenResponse _authOk() =>
    AuthorizationTokenResponse('A1', 'R1', null, 'ID1', 'Bearer', ['openid', 'offline_access'], null, null);

/// Gateway: 401 for token OLD, 200 for NEW; counts facade refreshes.
class _Gateway implements HttpClientAdapter {
  int facadeRefreshes = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? b, Future<void>? c) async {
    if (o.path.endsWith('/auth/refresh-token')) facadeRefreshes++;
    final ok = o.headers['Authorization'] == 'Bearer NEW';
    return ResponseBody.fromString(
        jsonEncode(ok ? {'result': true, 'data': {'userId': 1}} : {'result': false, 'code': 'COMMON_003', 'message': 'x'}),
        ok ? 200 : 401,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]});
  }

  @override
  void close({bool force = false}) {}
}

const config = OidcConfig(issuer: 'http://localhost:18180/realms/erp');

void main() {
  test('sign in stores the tokens as an OIDC session (PKCE request to erp-mobile)', () async {
    final tokens = MemoryTokenStorage();
    final appAuth = _FakeAppAuth()..authorizeResult = _authOk();
    await OidcAuth(config, tokens, appAuth).signIn();

    expect(await tokens.mode, AuthMode.oidc);
    expect(await tokens.refreshToken, 'R1');
    expect(await tokens.idToken, 'ID1');
    final req = appAuth.requests.single as AuthorizationTokenRequest;
    expect(req.clientId, 'erp-mobile');
    expect(req.redirectUrl, 'com.specom.hrm:/oauth2redirect');
    expect(req.scopes, containsAll(['openid', 'offline_access']));
    expect(req.allowInsecureConnections, isTrue, reason: 'http issuer of the local stack');
  });

  test('closing the browser is reported as OidcCancelled', () async {
    final appAuth = _FakeAppAuth()
      ..authorizeResult = PlatformException(code: 'authorize_and_exchange_code_failed', message: 'User cancelled flow');
    expect(() => OidcAuth(config, MemoryTokenStorage(), appAuth).signIn(), throwsA(isA<OidcCancelled>()));
  });

  test('refresh keeps the old refresh token when Keycloak does not rotate it', () async {
    final tokens = MemoryTokenStorage();
    await tokens.save(accessToken: 'OLD', refreshToken: 'R1', mode: AuthMode.oidc, idToken: 'ID1');
    final appAuth = _FakeAppAuth()..tokenResult = TokenResponse('NEW', null, null, null, 'Bearer', null, null);

    expect(await OidcAuth(config, tokens, appAuth).refresh(), isTrue);
    expect(await tokens.accessToken, 'NEW');
    expect(await tokens.refreshToken, 'R1');
    expect(await tokens.idToken, 'ID1');
    expect((appAuth.requests.single as TokenRequest).refreshToken, 'R1');
  });

  test('a refused refresh answers false', () async {
    final tokens = MemoryTokenStorage();
    await tokens.save(accessToken: 'OLD', refreshToken: 'R1', mode: AuthMode.oidc);
    final appAuth = _FakeAppAuth()..tokenResult = PlatformException(code: 'token_failed');
    expect(await OidcAuth(config, tokens, appAuth).refresh(), isFalse);
  });

  test('ApiClient refreshes an OIDC session through Keycloak, not the IAM facade', () async {
    final tokens = MemoryTokenStorage();
    await tokens.save(accessToken: 'OLD', refreshToken: 'R1', mode: AuthMode.oidc);
    final gateway = _Gateway();
    final appAuth = _FakeAppAuth()..tokenResult = TokenResponse('NEW', 'R2', null, null, 'Bearer', null, null);
    final api = ApiClient(
      baseUrl: 'http://gw/api/v1',
      tokens: tokens,
      dio: Dio()..httpClientAdapter = gateway,
      refreshDio: Dio(BaseOptions(baseUrl: 'http://gw/api/v1'))..httpClientAdapter = gateway,
    )..oidcRefresher = OidcAuth(config, tokens, appAuth).refresh;

    expect(await api.get<Map<String, dynamic>>('/me'), {'userId': 1});
    expect(gateway.facadeRefreshes, 0);
    expect(await tokens.refreshToken, 'R2');
  });

  test('password sessions stay on the facade; saving one clears an old id token', () async {
    final tokens = MemoryTokenStorage();
    await tokens.save(accessToken: 'A', refreshToken: 'R', mode: AuthMode.oidc, idToken: 'ID');
    await tokens.save(accessToken: 'B', refreshToken: 'S');
    expect(await tokens.mode, AuthMode.password);
    expect(await tokens.idToken, isNull);
  });

  test('logout of an OIDC session ends the Keycloak session and clears tokens', () async {
    final tokens = MemoryTokenStorage();
    await tokens.save(accessToken: 'A', refreshToken: 'R', mode: AuthMode.oidc, idToken: 'ID1');
    final appAuth = _FakeAppAuth();
    final repo = AuthRepository(
      ApiClient(baseUrl: 'http://gw/api/v1', tokens: tokens, dio: Dio()..httpClientAdapter = _Gateway()),
      tokens,
      OidcAuth(config, tokens, appAuth),
    );
    await repo.logout();

    expect(appAuth.endSessions, 1);
    expect((appAuth.requests.single as EndSessionRequest).idTokenHint, 'ID1');
    expect(await tokens.refreshToken, isNull);
  });
}
