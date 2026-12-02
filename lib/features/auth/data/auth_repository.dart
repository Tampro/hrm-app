import '../../../core/network/api_client.dart';
import '../../../core/storage/token_storage.dart';
import 'auth_models.dart';

/// IAM login facade (`/auth/*`) and `/me`.
class AuthRepository {
  AuthRepository(this._api, this._tokens);

  final ApiClient _api;
  final TokenStorage _tokens;

  Future<bool> get hasSession async => await _tokens.refreshToken != null;

  /// Throws `ApiException` with code [AuthErrorCode.mustChangePassword] when
  /// the account still has its temporary password.
  Future<void> login(String username, String password) async {
    final data = await _api.post<Map<String, dynamic>>('/auth/login',
        body: {'username': username, 'password': password});
    await _saveTokens(data);
  }

  /// First login: replace the temporary password, then sign in.
  Future<void> setInitialPassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) async {
    final data = await _api.post<Map<String, dynamic>?>('/auth/initial-password',
        body: {
          'username': username,
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        });
    if (data != null && data['accessToken'] != null) {
      await _saveTokens(data);
    } else {
      await login(username, newPassword);
    }
  }

  /// Emails a reset link (APP-BE-10: the link opens the web, not the app yet).
  Future<void> forgotPassword(String email) =>
      _api.post<dynamic>('/auth/forgot-password', body: {'email': email});

  Future<CurrentUser> me() async =>
      CurrentUser.fromJson(await _api.get<Map<String, dynamic>>('/me'));

  Future<void> changePassword(String currentPassword, String newPassword) =>
      _api.put<dynamic>('/me/password', body: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': newPassword,
      });

  /// Ends the session on the server too; local tokens are always cleared.
  Future<void> logout() async {
    final refreshToken = await _tokens.refreshToken;
    try {
      if (refreshToken != null) {
        await _api.post<dynamic>('/auth/logout',
            body: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Offline or already expired: signing out locally is enough.
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> _saveTokens(Map<String, dynamic> data) => _tokens.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
}
