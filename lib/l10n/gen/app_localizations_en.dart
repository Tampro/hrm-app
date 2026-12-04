// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'T-ERP';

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
  String get email => 'Email';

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

  @override
  String get home => 'Home';

  @override
  String get checkIn => 'Check in';

  @override
  String get checkOut => 'Check out';

  @override
  String get slideToCheckIn => 'Slide to check in';

  @override
  String get slideToCheckOut => 'Slide to check out';

  @override
  String checkedInAt(String time) {
    return 'Checked in at $time';
  }

  @override
  String checkedOutAt(String time) {
    return 'Checked out at $time';
  }

  @override
  String get shift => 'Shift';

  @override
  String get noShift => 'No shift assigned. Please contact HR.';

  @override
  String get late => 'Late';

  @override
  String get earlyDeparture => 'Left early';

  @override
  String get autoClockedOut => 'Clocked out by the system';

  @override
  String leaveBalance(String year) {
    return 'Leave balance $year';
  }

  @override
  String daysOf(String available, String total) {
    return '$available/$total days';
  }

  @override
  String get noLeaveBalance =>
      'No leave balance yet. HR needs to sync balances.';

  @override
  String pendingApplications(String count) {
    return 'Pending requests: $count';
  }

  @override
  String get applyLeave => 'Apply leave';

  @override
  String get recentApplications => 'Recent leave requests';

  @override
  String get noApplications => 'No leave requests yet';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get recordPresent => 'Present';

  @override
  String get recordAbsent => 'Absent';

  @override
  String get recordHalfDay => 'Half day';

  @override
  String get recordOnLeave => 'On leave';

  @override
  String get recordHoliday => 'Holiday';

  @override
  String get attendanceReport => 'Attendance';

  @override
  String get summaryPresent => 'Present';

  @override
  String get summaryLate => 'Late';

  @override
  String get summaryAbsent => 'Absent';

  @override
  String get summaryLeave => 'Leave';

  @override
  String get summaryHours => 'Total hours';

  @override
  String get noRecords => 'No attendance records this month';

  @override
  String get regularize => 'Correct';

  @override
  String regularizeTitle(String date) {
    return 'Correct attendance of $date';
  }

  @override
  String get requestedClockIn => 'Requested check-in';

  @override
  String get requestedClockOut => 'Requested check-out';

  @override
  String get keepUnchanged => 'Empty = unchanged';

  @override
  String get reason => 'Reason';

  @override
  String get submit => 'Submit';

  @override
  String get regularizationSent => 'Correction request sent';

  @override
  String get regularizationSentBadge => 'Request sent';

  @override
  String get myRequests => 'My correction requests';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get timeFormatHint => 'HH:mm';

  @override
  String get invalidTime => 'Invalid time (HH:mm)';

  @override
  String get atLeastOneTime => 'Enter a check-in or check-out time';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String monthTitle(String month, String year) {
    return '$month/$year';
  }

  @override
  String get activity => 'Activity';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get past => 'Past';

  @override
  String get leaveType => 'Leave type';

  @override
  String get startDate => 'From';

  @override
  String get endDate => 'To';

  @override
  String get dateHint => 'YYYY-MM-DD';

  @override
  String get invalidDate => 'Invalid date (YYYY-MM-DD)';

  @override
  String get endBeforeStart => 'End date must be on or after the start date';

  @override
  String remainingDays(String days) {
    return '$days days left';
  }

  @override
  String get noBalanceSynced => 'No balance yet';

  @override
  String get autoApproved => 'Approved at once';

  @override
  String get leaveSent => 'Leave request sent for approval';

  @override
  String get leaveApproved => 'Leave approved';

  @override
  String get cancelLeave => 'Cancel request';

  @override
  String get leaveCancelled => 'Leave request cancelled';

  @override
  String get noLeaveTypes => 'No leave type is available. Please contact HR.';

  @override
  String get payslips => 'Payslips';

  @override
  String get noPayslips => 'No payslips yet';

  @override
  String get netPay => 'Net pay';

  @override
  String get grossPay => 'Gross pay';

  @override
  String get totalDeductions => 'Total deductions';

  @override
  String get basicSalary => 'Basic salary';

  @override
  String get workingDays => 'Working days';

  @override
  String get presentDays => 'Days present';

  @override
  String get paidLeaveDays => 'Paid leave';

  @override
  String get unpaidLeaveDays => 'Unpaid leave';

  @override
  String get overtime => 'Overtime';

  @override
  String get earnings => 'Earnings';

  @override
  String get deductions => 'Deductions';

  @override
  String get payDate => 'Pay date';

  @override
  String payPeriod(String month, String year) {
    return 'Pay period $month/$year';
  }

  @override
  String get lopDeduction => 'Absence deduction';

  @override
  String get unpaidLeaveDeduction => 'Unpaid leave deduction';

  @override
  String get loanDeduction => 'Loan deduction';

  @override
  String get myLeaveRequests => 'My leave requests';

  @override
  String get notifications => 'Notifications';

  @override
  String get companyNews => 'Company news';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get noNews => 'No news yet';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get attachments => 'Attachments';

  @override
  String get highPriority => 'Important';

  @override
  String get documents => 'Documents';

  @override
  String get myDocuments => 'My documents';

  @override
  String get noDocuments => 'No documents yet';

  @override
  String get letters => 'Company letters';

  @override
  String get letterJoining => 'Joining letter';

  @override
  String get letterExperience => 'Experience certificate';

  @override
  String get letterNoc => 'No objection certificate (NOC)';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get expired => 'Expired';

  @override
  String get verified => 'Verified';

  @override
  String get cannotOpenFile => 'Cannot open the file';

  @override
  String get holidays => 'Holidays';

  @override
  String get upcomingHolidays => 'Upcoming holidays';

  @override
  String get noHolidays => 'No holidays in the next 12 months';

  @override
  String holidayDays(String days) {
    return '$days days';
  }

  @override
  String get unpaidHoliday => 'Unpaid';

  @override
  String get seeAll => 'See all';

  @override
  String get editContact => 'Edit contact details';

  @override
  String get addressLine1 => 'Address';

  @override
  String get addressLine2 => 'Address line 2';

  @override
  String get city => 'City';

  @override
  String get stateProvince => 'District / State';

  @override
  String get country => 'Country';

  @override
  String get postalCode => 'Postal code';

  @override
  String get emergencyContact => 'Emergency contact';

  @override
  String get emergencyName => 'Name';

  @override
  String get emergencyRelationship => 'Relationship';

  @override
  String get emergencyPhone => 'Phone';

  @override
  String get contactSaved => 'Contact details saved';

  @override
  String get invalidPhone => 'Invalid phone number';

  @override
  String tooLong(String max) {
    return 'At most $max characters';
  }

  @override
  String get identityManagedByHr =>
      'Name, email, bank details and job are managed by HR.';

  @override
  String get navReport => 'Attendance';

  @override
  String get navLeave => 'Leave';

  @override
  String get profile => 'Profile';

  @override
  String get myProfile => 'My profile';

  @override
  String get changePassword => 'Change password';

  @override
  String get onboarding1Title => 'Clock in from your phone';

  @override
  String get onboarding1Body =>
      'Check in, check out and see your monthly attendance in the app.';

  @override
  String get onboarding2Title => 'Leave and corrections in a tap';

  @override
  String get onboarding2Body =>
      'Send leave and correction requests and follow their approval.';

  @override
  String get onboarding3Title => 'Payslips and documents';

  @override
  String get onboarding3Body =>
      'See your payslips, documents and company news anytime.';

  @override
  String get breakTime => 'Break';

  @override
  String get startBreak => 'Start break';

  @override
  String get endBreak => 'End break';

  @override
  String onBreakSince(String time) {
    return 'On break since $time';
  }

  @override
  String breakTotal(String hours) {
    return '$hours h of break';
  }

  @override
  String get attachment => 'Attachment';

  @override
  String get addAttachment => 'Attach image/PDF (≤ 5 MB)';

  @override
  String get removeAttachment => 'Remove file';

  @override
  String get fileTooLarge => 'The file is larger than 5 MB';

  @override
  String get fileTypeNotAllowed => 'Only JPEG, PNG or PDF';

  @override
  String get uploading => 'Uploading…';

  @override
  String get tooManyRequests =>
      'Too many attempts, please try again in a few minutes';

  @override
  String get myOvertime => 'My overtime';

  @override
  String get registerOvertime => 'Register overtime';

  @override
  String get overtimeRate => 'Rate';

  @override
  String get workDate => 'Work date';

  @override
  String get plannedHours => 'Planned hours';

  @override
  String get actualHours => 'Actual hours';

  @override
  String get confirmActualHours => 'Confirm actual hours';

  @override
  String get hoursRange => 'Between 0.25 and 24 hours';

  @override
  String hoursShort(String hours) {
    return '$hours h';
  }

  @override
  String get noOvertime => 'No overtime requests yet';

  @override
  String get noOvertimeRates =>
      'No overtime rate is available. Please contact HR.';

  @override
  String get overtimeSent => 'Overtime request sent to your manager';

  @override
  String get overtimeCancelled => 'Overtime request cancelled';

  @override
  String get approvals => 'Approvals';

  @override
  String pendingForMe(String count) {
    return 'Waiting for my approval: $count';
  }

  @override
  String get noPendingApprovals => 'Nothing to approve';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get commentsOptional => 'Comments (optional)';

  @override
  String get approvedDone => 'Approved';

  @override
  String get rejectedDone => 'Rejected';

  @override
  String get ssoLogin => 'Sign in with company account';

  @override
  String get orPassword => 'or sign in with a password';

  @override
  String get ssoFailed => 'Browser sign-in failed';

  @override
  String get editLeave => 'Edit leave request';

  @override
  String get leaveUpdated => 'Leave request updated';

  @override
  String get aiAssistant => 'AI assistant';

  @override
  String get aiSubtitle => 'Ask about company rules, processes and guides';

  @override
  String get aiPrivacyNote =>
      'Do not enter personal information or confidential data.';

  @override
  String get aiAttachWarning =>
      'Files are sent to an external AI service (OpenAI). Do not attach documents with personal or confidential data.';

  @override
  String get aiAskHint => 'Ask a question…';

  @override
  String get aiAnswering => 'Answering…';

  @override
  String get aiNewConversation => 'New conversation';

  @override
  String get aiStop => 'Stop';

  @override
  String get aiSend => 'Send';

  @override
  String get aiRetry => 'Ask again';

  @override
  String get aiUnavailable =>
      'The AI assistant is not available yet. Please try again later.';

  @override
  String get aiNoErpData =>
      'The assistant cannot read your attendance or profile data.';

  @override
  String get aiSuggestion1 => 'How do I apply for annual leave?';

  @override
  String get aiSuggestion2 => 'What are the company\'s overtime rules?';

  @override
  String get aiSuggestion3 => 'What should I do if I forgot to clock in?';

  @override
  String get aiTooManyFiles => 'At most 6 files per question';

  @override
  String get aiFileType =>
      'Only png/jpg/webp images and xlsx/docx/sql/csv/json/md documents (no PDF)';

  @override
  String get aiFileSize => 'Images up to 5 MB, documents up to 25 MB';

  @override
  String get aiStopped => 'Stopped';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as the device';

  @override
  String get aiConsentTitle => 'Send questions to an external AI service?';

  @override
  String get aiConsentBody =>
      'Your questions and attached files are sent to a third-party AI service (OpenAI, through Specom AI) to produce the answer. The assistant does not read your attendance or profile data. Do not enter personal information or confidential data.';

  @override
  String get aiConsentAccept => 'Agree';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String clockInAt(String where) {
    return 'In: $where';
  }

  @override
  String clockOutAt(String where) {
    return 'Out: $where';
  }

  @override
  String clockMethodGps(String meters) {
    return 'GPS ±$meters m';
  }

  @override
  String get clockMethodGpsNoAccuracy => 'GPS';

  @override
  String get clockMethodQr => 'QR';

  @override
  String get clockMethodManual => 'No location';

  @override
  String get openMap => 'Show on map';

  @override
  String get cannotOpenMap => 'Couldn\'t open the map';

  @override
  String get forgotCodeSubtitle =>
      'Enter your work email. We\'ll send a 6-digit code to reset your password.';

  @override
  String get sendCode => 'Send code';

  @override
  String codeSentTo(String email) {
    return 'If $email has an account, a 6-digit code has been sent to it. The code is valid for 10 minutes.';
  }

  @override
  String get resetCode => '6-digit code';

  @override
  String get invalidResetCode => 'The code is exactly 6 digits';

  @override
  String get resendCode => 'Resend code';

  @override
  String resendCodeIn(int seconds) {
    return 'Resend code in ${seconds}s';
  }

  @override
  String get resetPassword => 'Reset password';

  @override
  String get passwordResetDone =>
      'Your password has been reset. Log in with the new password.';

  @override
  String get changeEmail => 'Change email';

  @override
  String get errorUnexpected => 'Something went wrong';

  @override
  String errorUnexpectedStatus(String status) {
    return 'Something went wrong ($status)';
  }

  @override
  String get errorNoConnection =>
      'Can\'t reach the server. Check your connection and try again.';
}
