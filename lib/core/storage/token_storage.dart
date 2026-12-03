import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// How the stored session was obtained; decides how it is refreshed and ended.
enum AuthMode {
  /// IAM facade `/auth/login` (username + password); refresh via `/auth/refresh-token`.
  password,

  /// Keycloak Authorization Code + PKCE in the system browser (APP-BE-11);
  /// refresh and logout go to Keycloak with the `erp-mobile` client.
  oidc,
}

/// Tokens of the signed-in user.
abstract class TokenStorage {
  Future<String?> get accessToken;
  Future<String?> get refreshToken;

  /// Needed to end a Keycloak session (`id_token_hint`); null for [AuthMode.password].
  Future<String?> get idToken;

  /// Null for sessions stored before the mode existed: treated as [AuthMode.password].
  Future<AuthMode?> get mode;

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    AuthMode mode = AuthMode.password,
    String? idToken,
  });

  Future<void> clear();
}

/// Keychain (iOS) / EncryptedSharedPreferences-backed keystore (Android).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _access = 'access_token';
  static const _refresh = 'refresh_token';
  static const _id = 'id_token';
  static const _mode = 'auth_mode';

  @override
  Future<String?> get accessToken => _storage.read(key: _access);

  @override
  Future<String?> get refreshToken => _storage.read(key: _refresh);

  @override
  Future<String?> get idToken => _storage.read(key: _id);

  @override
  Future<AuthMode?> get mode async {
    final name = await _storage.read(key: _mode);
    return AuthMode.values.where((m) => m.name == name).firstOrNull;
  }

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    AuthMode mode = AuthMode.password,
    String? idToken,
  }) async {
    await _storage.write(key: _access, value: accessToken);
    await _storage.write(key: _refresh, value: refreshToken);
    await _storage.write(key: _mode, value: mode.name);
    if (idToken != null) {
      await _storage.write(key: _id, value: idToken);
    } else if (mode == AuthMode.password) {
      await _storage.delete(key: _id);
    }
  }

  @override
  Future<void> clear() async {
    for (final k in [_access, _refresh, _id, _mode]) {
      await _storage.delete(key: k);
    }
  }
}

/// For tests.
class MemoryTokenStorage implements TokenStorage {
  String? _accessToken;
  String? _refreshToken;
  String? _idToken;
  AuthMode? _mode;

  @override
  Future<String?> get accessToken async => _accessToken;

  @override
  Future<String?> get refreshToken async => _refreshToken;

  @override
  Future<String?> get idToken async => _idToken;

  @override
  Future<AuthMode?> get mode async => _mode;

  @override
  Future<void> save({
    required String accessToken,
    required String refreshToken,
    AuthMode mode = AuthMode.password,
    String? idToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    _mode = mode;
    if (idToken != null) {
      _idToken = idToken;
    } else if (mode == AuthMode.password) {
      _idToken = null;
    }
  }

  @override
  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    _idToken = null;
    _mode = null;
  }
}
