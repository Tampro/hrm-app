// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'HRM';

  @override
  String get login => 'Log in';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in with the account your company gave you';

  @override
  String get username => 'Email or username';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get firstLoginTitle => 'Change your first password';

  @override
  String get firstLoginSubtitle =>
      'This account uses a temporary password. Set a new one to continue.';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordTooShort => 'At least 8 characters';

  @override
  String get passwordMismatch => 'Passwords do not match';

  @override
  String get save => 'Save';

  @override
  String get continueLabel => 'Continue';

  @override
  String get forgotTitle => 'Forgot password';

  @override
  String get forgotSubtitle =>
      'Enter your company email. We will send you a link to reset your password.';

  @override
  String get email => 'Email';

  @override
  String get sendLink => 'Send link';

  @override
  String get resetLinkSent =>
      'If the email exists, a reset link has been sent. Open it to set a new password, then log in again.';

  @override
  String get backToLogin => 'Back to log in';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirm => 'Do you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get noEmployeeProfile =>
      'This account has no employee profile. Please contact HR.';

  @override
  String get retry => 'Retry';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get employeeNo => 'Employee ID';

  @override
  String get designation => 'Designation';

  @override
  String get department => 'Department';

  @override
  String get branch => 'Branch';

  @override
  String get reportsTo => 'Reports to';

  @override
  String get dateOfJoining => 'Date of joining';

  @override
  String get employmentType => 'Employment type';

  @override
  String get phone => 'Phone number';

  @override
  String get address => 'Address';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get gender => 'Gender';

  @override
  String get fullName => 'Full name';

  @override
  String get personal => 'Personal';

  @override
  String get professional => 'Professional';
}
