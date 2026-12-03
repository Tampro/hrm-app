import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

import '../../../core/storage/token_storage.dart';

/// Keycloak client for the mobile app (APP-BE-11).
class OidcConfig {
  const OidcConfig({
    required this.issuer,
    this.clientId = 'erp-mobile',
    this.redirectUrl = 'com.specom.hrm:/oauth2redirect',
    this.scopes = const ['openid', 'offline_access'],
  });

  /// e.g. `https://<keycloak host>/realms/erp`; discovery is read from it.
  final String issuer;
  final String clientId;

  /// Must match `appAuthRedirectScheme` in android/app/build.gradle.
  final String redirectUrl;

  /// `offline_access`: a 30-day refresh token ("stay signed in").
  final List<String> scopes;

  /// Plain-HTTP issuers are only for a local stack.
  bool get insecure => issuer.startsWith('http://');
}

/// The user cancelled the browser sign-in; nothing to report.
class OidcCancelled implements Exception {}

/// Authorization Code + PKCE (S256) in the system browser.
/// Tokens are stored with [AuthMode.oidc] so refresh and logout go back to Keycloak.
class OidcAuth {
  OidcAuth(this.config, this._tokens, [FlutterAppAuth? appAuth]) : _appAuth = appAuth ?? const FlutterAppAuth();

  final OidcConfig config;
  final TokenStorage _tokens;
  final FlutterAppAuth _appAuth;

  /// Throws [OidcCancelled] when the user closes the browser.
  Future<void> signIn() async {
    try {
      final r = await _appAuth.authorizeAndExchangeCode(AuthorizationTokenRequest(
        config.clientId,
        config.redirectUrl,
        issuer: config.issuer,
        scopes: config.scopes,
        allowInsecureConnections: config.insecure,
      ));
      await _save(r.accessToken, r.refreshToken, r.idToken);
    } on PlatformException catch (e) {
      if (_isCancel(e)) throw OidcCancelled();
      rethrow;
    }
  }

  /// New tokens from the stored refresh token; false when Keycloak refuses
  /// (expired after 30 idle days, revoked, or offline).
  Future<bool> refresh() async {
    final refreshToken = await _tokens.refreshToken;
    if (refreshToken == null) return false;
    try {
      final r = await _appAuth.token(TokenRequest(
        config.clientId,
        config.redirectUrl,
        issuer: config.issuer,
        refreshToken: refreshToken,
        scopes: config.scopes,
        allowInsecureConnections: config.insecure,
      ));
      await _save(r.accessToken, r.refreshToken ?? refreshToken, r.idToken);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Ends the Keycloak session (best effort); local tokens are cleared by the caller.
  Future<void> signOut() async {
    try {
      await _appAuth.endSession(EndSessionRequest(
        idTokenHint: await _tokens.idToken,
        postLogoutRedirectUrl: config.redirectUrl,
        issuer: config.issuer,
        allowInsecureConnections: config.insecure,
      ));
    } catch (_) {
      // Offline, or the browser closed: the local sign-out still happens.
    }
  }

  Future<void> _save(String? access, String? refresh, String? idToken) async {
    if (access == null || refresh == null) {
      throw StateError('Keycloak answered without tokens');
    }
    await _tokens.save(accessToken: access, refreshToken: refresh, mode: AuthMode.oidc, idToken: idToken);
  }

  static bool _isCancel(PlatformException e) =>
      e.code.contains('cancel') || (e.message ?? '').toLowerCase().contains('cancel');
}
