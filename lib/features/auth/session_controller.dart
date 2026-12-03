import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../employee/data/employee.dart';
import '../employee/data/employee_repository.dart';
import 'data/auth_models.dart';
import '../notifications/data/push_service.dart';
import 'data/auth_repository.dart';

/// Who is signed in: the IAM user (`/me`) and their employee profile
/// (`/employees/me`). Lives for the whole app.
class SessionController extends GetxService {
  SessionController(this._auth, this._employees, [this._push]);

  /// Push registration (APP-BE-08); optional, never blocks sign-in.
  final PushService? _push;

  final AuthRepository _auth;
  final EmployeeRepository _employees;

  final user = Rxn<CurrentUser>();
  final employee = Rxn<Employee>();

  /// Set when the account has no employee ProfilePage (404) or lacks
  /// `EMPLOYEE_SELF` (403): the app still opens, with the IAM username only.
  final employeeError = RxnString();

  bool get isSignedIn => user.value != null;

  /// Name to show in headers: the employee's full name, else the username.
  String get displayName => employee.value?.fullName.isNotEmpty == true
      ? employee.value!.fullName
      : user.value?.username ?? '';

  Future<bool> get hasStoredSession => _auth.hasSession;

  Future<void> login(String username, String password) async {
    await _auth.login(username, password);
    await loadProfile();
  }

  Future<void> setInitialPassword({
    required String username,
    required String currentPassword,
    required String newPassword,
  }) async {
    await _auth.setInitialPassword(
      username: username,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    await loadProfile();
  }

  /// Keycloak sign-in in the browser (APP-BE-11), then my profile.
  bool get ssoAvailable => _auth.oidc != null;

  Future<void> loginWithSso() async {
    await _auth.loginWithSso();
    await loadProfile();
  }

  Future<void> forgotPassword(String email) => _auth.forgotPassword(email);

  Future<void> changePassword(String current, String next) =>
      _auth.changePassword(current, next);

  /// Loads `/me` (must succeed) and `/employees/me` (may be missing).
  Future<void> loadProfile() async {
    user.value = await _auth.me();
    try {
      employee.value = await _employees.me();
      employeeError.value = null;
    } on ApiException catch (e) {
      if (e.isUnauthorized || e.isNetwork) rethrow;
      employee.value = null;
      employeeError.value = e.message;
    }
    _push?.start(locale: Get.locale?.languageCode ?? 'vi');
  }

  /// Saves my contact block; the profile shown everywhere is refreshed.
  Future<void> updateContact(ContactInfo contact) async {
    employee.value = await _employees.updateContact(contact);
  }

  Future<void> logout() async {
    // Before the tokens go: the device DELETE needs them.
    await _push?.stop();
    await _auth.logout();
    clear();
  }

  void clear() {
    user.value = null;
    employee.value = null;
    employeeError.value = null;
  }
}
