/// Ids of [TestId] widgets, shared with the Appium tests in `e2e-mobile/`.
/// Changing one breaks the tests: update `e2e-mobile/pages/*` too.
class TestIds {
  TestIds._();

  static const onboardingSignIn = 'onboarding_sign_in';

  static const loginUsername = 'login_username';
  static const loginPassword = 'login_password';
  static const loginSubmit = 'login_submit';
  static const loginForgot = 'login_forgot';

  static const firstLoginNew = 'first_login_new';
  static const firstLoginConfirm = 'first_login_confirm';
  static const firstLoginSubmit = 'first_login_submit';

  static const homeUserName = 'home_user_name';
  static const homeUserSubtitle = 'home_user_subtitle';

  static const navHome = 'nav_home';
  static const navActivity = 'nav_activity';
  static const navReport = 'nav_report';
  static const navProfile = 'nav_profile';

  static const profileName = 'profile_name';
  static const profileDesignation = 'profile_designation';
  static const profileLogout = 'profile_logout';
  static const logoutConfirm = 'logout_confirm';
  static const logoutCancel = 'logout_cancel';

  static const splashRetry = 'splash_retry';

  /// Text of the SnackBar shown by `showError` (API errors, confirmations).
  static const snackbarMessage = 'snackbar_message';
}
