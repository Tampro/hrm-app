import 'dart:convert';
import 'dart:typed_data';

import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

const base = 'http://gw/api/v1';

Map<String, dynamic> ok(Object? data) => {'result': true, 'data': data};

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late MemoryTokenStorage tokens;
  late ApiClient api;

  setUp(() async {
    dio = Dio();
    adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
    tokens = MemoryTokenStorage();
    api = ApiClient(baseUrl: base, tokens: tokens, dio: dio);
  });

  test('unwraps the envelope and sends token + language', () async {
    await tokens.save(accessToken: 'A1', refreshToken: 'R1');
    adapter.onGet('/me', (s) => s.reply(200, ok({'userId': 1})),
        headers: {'Authorization': 'Bearer A1', 'Accept-Language': 'vi'});

    final data = await api.get<Map<String, dynamic>>('/me');

    expect(data, {'userId': 1});
  });

  test('error body becomes ApiException with code and traceId', () async {
    adapter.onPost('/auth/login', (s) => s.reply(401, {
          'result': false,
          'code': 'AUTH_001',
          'message': 'Sai mật khẩu',
          'traceId': 't-1',
        }));

    expect(
      () => api.post('/auth/login', body: {}),
      throwsA(isA<ApiException>()
          .having((e) => e.code, 'code', 'AUTH_001')
          .having((e) => e.status, 'status', 401)
          .having((e) => e.traceId, 'traceId', 't-1')),
    );
  });

  test('login is public: no Authorization header', () async {
    await tokens.save(accessToken: 'A1', refreshToken: 'R1');
    String? sentAuth;
    dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      sentAuth = o.headers['Authorization'] as String?;
      h.next(o);
    }));
    adapter.onPost('/auth/login', (s) => s.reply(200, ok({})));

    await api.post('/auth/login', body: {});

    expect(sentAuth, isNull);
  });

  test('network failure is reported as such', () async {
    adapter.onGet('/me', (s) => s.throws(
        0,
        DioException.connectionError(
            requestOptions: RequestOptions(path: '/me'), reason: 'offline')));

    expect(
      () => api.get('/me'),
      throwsA(isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true)),
    );
  });

  test('401 refreshes the pair once and replays the request', () async {
    final gateway = _FakeGateway();
    final mainDio = Dio()..httpClientAdapter = gateway;
    final refreshDio = Dio(BaseOptions(baseUrl: base))..httpClientAdapter = gateway;
    api = ApiClient(baseUrl: base, tokens: tokens, dio: mainDio, refreshDio: refreshDio);
    await tokens.save(accessToken: 'OLD', refreshToken: 'R1');

    // Two calls at once: only one refresh may happen.
    final results = await Future.wait([
      api.get<Map<String, dynamic>>('/me'),
      api.get<Map<String, dynamic>>('/me'),
    ]);

    expect(results, [
      {'userId': 1},
      {'userId': 1},
    ]);
    expect(gateway.refreshCalls, 1);
    expect(await tokens.refreshToken, 'R2');
  });

  test('a failed refresh clears the tokens and reports session expiry', () async {
    await tokens.save(accessToken: 'OLD', refreshToken: 'BAD');
    var expired = false;
    api.onSessionExpired = () => expired = true;
    adapter.onGet('/me', (s) => s.reply(401, {'result': false, 'code': 'COMMON_003', 'message': 'x'}));

    // The refresh call goes through a separate Dio to the unreachable host
    // `gw`, so it fails like an expired refresh token would.
    await expectLater(() => api.get('/me'), throwsA(isA<ApiException>()));

    expect(expired, isTrue);
    expect(await tokens.refreshToken, isNull);
  });
}

/// `/me` accepts only the token `NEW`; `/auth/refresh-token` swaps R1 → NEW/R2.
class _FakeGateway implements HttpClientAdapter {
  int refreshCalls = 0;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    if (options.path.endsWith('/auth/refresh-token')) {
      refreshCalls++;
      return _json(200, ok({'accessToken': 'NEW', 'refreshToken': 'R2'}));
    }
    if (options.headers['Authorization'] == 'Bearer NEW') {
      return _json(200, ok({'userId': 1}));
    }
    return _json(401, {'result': false, 'code': 'COMMON_003', 'message': 'x'});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}
