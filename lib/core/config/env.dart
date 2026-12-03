import 'package:flutter/foundation.dart';

/// Build-time configuration, passed with `--dart-define`.
///
/// ```
/// flutter run --dart-define=API_BASE_URL=http://10.0.2.2:18080/api/v1
/// ```
class Env {
  Env._();

  static const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Public privacy policy page (required by both stores). Empty = the
  /// Profile link and the AI consent link are hidden.
  static const String privacyPolicyUrl = String.fromEnvironment('PRIVACY_POLICY_URL');

  /// Base URL of the ERP gateway, including `/api/v1`.
  ///
  /// Without `API_BASE_URL`, the local gateway is used: the Android emulator
  /// reaches the host machine through `10.0.2.2`, every other target through
  /// `localhost`.
  /// `AUTH_ISSUER` (name used by the backend handoff) or `OIDC_ISSUER`.
  static const String _oidcIssuer =
      String.fromEnvironment('AUTH_ISSUER', defaultValue: String.fromEnvironment('OIDC_ISSUER'));

  /// Keycloak issuer for browser sign-in (PKCE, APP-BE-11), e.g.
  /// `https://<host>/realms/erp`. Empty = password login only. It must be the
  /// issuer Keycloak advertises and reachable from the device.
  static String get oidcIssuer => _oidcIssuer;

  static String get apiBaseUrl {
    if (_apiBaseUrl.isNotEmpty) return _apiBaseUrl;
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return isAndroid
        ? 'http://10.0.2.2:18080/api/v1'
        : 'http://localhost:18080/api/v1';
  }
}
