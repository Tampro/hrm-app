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
  String get applyLeaveUnavailable =>
      'Leave requests cannot be sent from the app yet (waiting for system support). Please ask HR.';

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
}
