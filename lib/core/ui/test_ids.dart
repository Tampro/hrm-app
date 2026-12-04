/// Ids of [TestId] widgets, shared with the Appium tests in `e2e-mobile/`.
/// Changing one breaks the tests: update `e2e-mobile/pages/*` too.
class TestIds {
  TestIds._();

  static const onboardingSignIn = 'onboarding_sign_in';

  static const loginUsername = 'login_username';
  static const loginPassword = 'login_password';
  static const loginSubmit = 'login_submit';
  static const loginForgot = 'login_forgot';
  static const forgotEmail = 'forgot_email';
  static const forgotSend = 'forgot_send';
  static const forgotCode = 'forgot_code';
  static const forgotNewPassword = 'forgot_new_password';
  static const forgotConfirmPassword = 'forgot_confirm_password';
  static const forgotReset = 'forgot_reset';
  static const forgotResend = 'forgot_resend';
  static const loginSso = 'login_sso';

  static const firstLoginNew = 'first_login_new';
  static const firstLoginConfirm = 'first_login_confirm';
  static const firstLoginSubmit = 'first_login_submit';

  static const homeUserName = 'home_user_name';
  static const homeUserSubtitle = 'home_user_subtitle';

  static const homeShift = 'home_shift';
  static const homeCheckInTime = 'home_check_in_time';
  static const homeCheckOutTime = 'home_check_out_time';
  static const homeCheckInSlider = 'home_check_in_slider';
  static const homeCheckOutSlider = 'home_check_out_slider';
  static const homeLeaveBalances = 'home_leave_balances';
  static const homeApplyLeave = 'home_apply_leave';
  static const homeError = 'home_error';

  static const reportMonthTitle = 'report_month_title';
  static const reportPrevMonth = 'report_prev_month';
  static const reportNextMonth = 'report_next_month';
  static const reportSummary = 'report_summary';
  static const reportError = 'report_error';
  static String reportDay(String date) => 'report_day_$date';
  static String reportRegularize(String date) => 'report_regularize_$date';
  static String reportLocation(String date) => 'report_location_$date';
  static const regularizeClockIn = 'regularize_clock_in';
  static const regularizeClockOut = 'regularize_clock_out';
  static const regularizeReason = 'regularize_reason';
  static const regularizeSubmit = 'regularize_submit';
  static String regularizationCancel(String date) => 'regularization_cancel_$date';

  static String activityLeave(String id) => 'activity_leave_$id';

  static const leaveType = 'leave_type';
  static String leaveTypeOption(String id) => 'leave_type_option_$id';
  static const leaveStart = 'leave_start';
  static const leaveEnd = 'leave_end';
  static const leaveReason = 'leave_reason';
  static const leaveSubmit = 'leave_submit';
  static const leaveFormError = 'leave_form_error';
  static String leaveCancel(String id) => 'leave_cancel_$id';
  static String leaveEdit(String id) => 'leave_edit_$id';

  static const profilePayslips = 'profile_payslips';
  static String payslipItem(String id) => 'payslip_item_$id';
  static const payslipNetPay = 'payslip_net_pay';
  static const payslipsEmpty = 'payslips_empty';
  static const payslipsError = 'payslips_error';

  static const homeBell = 'home_bell';
  static const homeUnreadBadge = 'home_unread_badge';
  static const tabNotifications = 'tab_notifications';
  static const tabNews = 'tab_news';
  static const markAllRead = 'mark_all_read';
  static String feedItem(String id) => 'feed_item_$id';
  static String newsItem(String id) => 'news_item_$id';
  static const newsContent = 'news_content';
  static const notificationsEmpty = 'notifications_empty';

  static String documentItem(String id) => 'document_item_$id';
  static String letter(String type) => 'letter_$type';
  static const documentsEmpty = 'documents_empty';
  static const myProfilePersonal = 'my_profile_personal';
  static const myProfileProfessional = 'my_profile_professional';
  static const myProfileDocuments = 'my_profile_documents';
  static const profileMyProfile = 'profile_my_profile';
  static const profileChangePassword = 'profile_change_password';

  static const homeNextHoliday = 'home_next_holiday';
  static String holidayItem(String id) => 'holiday_item_$id';
  static const holidaysEmpty = 'holidays_empty';

  static String contactField(String name) => 'contact_$name';
  static const contactSave = 'contact_save';
  static const contactError = 'contact_error';
  static const profileEdit = 'profile_edit';

  static const homeBreak = 'home_break';
  static const homeBreakButton = 'home_break_button';
  static const leaveAttach = 'leave_attach';
  static const leaveAttachmentName = 'leave_attachment_name';

  static const homeOvertime = 'home_overtime';
  static const homeApprovals = 'home_approvals';
  static const profileApprovals = 'profile_approvals';
  static const overtimeRegister = 'overtime_register';
  static const overtimeRate = 'overtime_rate';
  static const overtimeDate = 'overtime_date';
  static const overtimeHours = 'overtime_hours';
  static const overtimeReason = 'overtime_reason';
  static const overtimeSubmit = 'overtime_submit';
  static const overtimeError = 'overtime_error';
  static String overtimeItem(String id) => 'overtime_item_$id';
  static String overtimeCancel(String id) => 'overtime_cancel_$id';
  static const approvalsLeaveTab = 'approvals_leave_tab';
  static const approvalsOvertimeTab = 'approvals_overtime_tab';
  static const approvalsCorrectionsTab = 'approvals_corrections_tab';
  static String approveButton(String id) => 'approve_$id';
  static String rejectButton(String id) => 'reject_$id';
  static const decisionComments = 'decision_comments';
  static const decisionConfirm = 'decision_confirm';

  static const homeAi = 'home_ai';
  static const aiInput = 'ai_input';
  static const aiSend = 'ai_send';
  static const aiStop = 'ai_stop';
  static const aiAttach = 'ai_attach';
  static const aiNew = 'ai_new';
  static const aiPrivacyNote = 'ai_privacy_note';
  static const aiConsentAccept = 'ai_consent_accept';
  static const aiConsentCancel = 'ai_consent_cancel';
  static const privacyPolicyLink = 'privacy_policy_link';
  static const profilePrivacy = 'profile_privacy';
  static String aiMessage(int index) => 'ai_message_$index';
  static String aiError(int index) => 'ai_error_$index';

  static const profileLanguage = 'profile_language';
  static String languageOption(String code) => 'language_$code';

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
