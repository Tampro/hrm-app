/// `GET /me`: the signed-in user, company, roles and permissions.
class CurrentUser {
  CurrentUser({
    required this.userId,
    required this.username,
    this.companyId,
    this.roles = const [],
    this.permissions = const [],
  });

  final String userId;
  final String username;
  final String? companyId;
  final List<String> roles;
  final List<String> permissions;

  bool can(String permission) => permissions.contains(permission);

  factory CurrentUser.fromJson(Map<String, dynamic> json) => CurrentUser(
        userId: '${json['userId']}',
        username: json['username'] as String,
        companyId: json['companyId']?.toString(),
        roles: List<String>.from(json['roles'] as List? ?? const []),
        permissions: List<String>.from(json['permissions'] as List? ?? const []),
      );
}

/// Business codes of the IAM login facade the app reacts to.
class AuthErrorCode {
  AuthErrorCode._();

  /// Wrong username or password.
  static const badCredentials = 'AUTH_001';

  /// The temporary password must be replaced before the first login.
  static const mustChangePassword = 'AUTH_004';
}
