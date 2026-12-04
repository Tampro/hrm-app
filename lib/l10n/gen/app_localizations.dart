import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
    Locale('vi')
  ];

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'T-ERP'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập'**
  String get login;

  /// No description provided for @welcomeBack.
  ///
  /// In vi, this message translates to:
  /// **'Chào mừng trở lại'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng tài khoản công ty cấp'**
  String get loginSubtitle;

  /// No description provided for @username.
  ///
  /// In vi, this message translates to:
  /// **'Email hoặc tên đăng nhập'**
  String get username;

  /// No description provided for @password.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu?'**
  String get forgotPassword;

  /// No description provided for @fieldRequired.
  ///
  /// In vi, this message translates to:
  /// **'Vui lòng nhập thông tin này'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In vi, this message translates to:
  /// **'Email không hợp lệ'**
  String get invalidEmail;

  /// No description provided for @firstLoginTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu lần đầu'**
  String get firstLoginTitle;

  /// No description provided for @firstLoginSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản đang dùng mật khẩu tạm. Hãy đặt mật khẩu mới để tiếp tục.'**
  String get firstLoginSubtitle;

  /// No description provided for @temporaryPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu tạm'**
  String get temporaryPassword;

  /// No description provided for @currentPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu hiện tại'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu mới'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In vi, this message translates to:
  /// **'Nhập lại mật khẩu mới'**
  String get confirmPassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu tối thiểu 8 ký tự'**
  String get passwordTooShort;

  /// No description provided for @passwordMismatch.
  ///
  /// In vi, this message translates to:
  /// **'Mật khẩu nhập lại không khớp'**
  String get passwordMismatch;

  /// No description provided for @save.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get save;

  /// No description provided for @continueLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục'**
  String get continueLabel;

  /// No description provided for @forgotTitle.
  ///
  /// In vi, this message translates to:
  /// **'Quên mật khẩu'**
  String get forgotTitle;

  /// No description provided for @email.
  ///
  /// In vi, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @logout.
  ///
  /// In vi, this message translates to:
  /// **'Đăng xuất'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bạn có chắc muốn đăng xuất?'**
  String get logoutConfirm;

  /// No description provided for @cancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get cancel;

  /// No description provided for @sessionExpired.
  ///
  /// In vi, this message translates to:
  /// **'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.'**
  String get sessionExpired;

  /// No description provided for @noEmployeeProfile.
  ///
  /// In vi, this message translates to:
  /// **'Tài khoản chưa gắn hồ sơ nhân viên. Liên hệ HR.'**
  String get noEmployeeProfile;

  /// No description provided for @retry.
  ///
  /// In vi, this message translates to:
  /// **'Thử lại'**
  String get retry;

  /// No description provided for @passwordChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi mật khẩu'**
  String get passwordChanged;

  /// No description provided for @employeeNo.
  ///
  /// In vi, this message translates to:
  /// **'Mã nhân viên'**
  String get employeeNo;

  /// No description provided for @designation.
  ///
  /// In vi, this message translates to:
  /// **'Chức danh'**
  String get designation;

  /// No description provided for @department.
  ///
  /// In vi, this message translates to:
  /// **'Phòng ban'**
  String get department;

  /// No description provided for @branch.
  ///
  /// In vi, this message translates to:
  /// **'Chi nhánh'**
  String get branch;

  /// No description provided for @reportsTo.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý trực tiếp'**
  String get reportsTo;

  /// No description provided for @dateOfJoining.
  ///
  /// In vi, this message translates to:
  /// **'Ngày vào làm'**
  String get dateOfJoining;

  /// No description provided for @employmentType.
  ///
  /// In vi, this message translates to:
  /// **'Loại hợp đồng'**
  String get employmentType;

  /// No description provided for @phone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get address;

  /// No description provided for @dateOfBirth.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sinh'**
  String get dateOfBirth;

  /// No description provided for @gender.
  ///
  /// In vi, this message translates to:
  /// **'Giới tính'**
  String get gender;

  /// No description provided for @fullName.
  ///
  /// In vi, this message translates to:
  /// **'Họ và tên'**
  String get fullName;

  /// No description provided for @personal.
  ///
  /// In vi, this message translates to:
  /// **'Cá nhân'**
  String get personal;

  /// No description provided for @professional.
  ///
  /// In vi, this message translates to:
  /// **'Công việc'**
  String get professional;

  /// No description provided for @home.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get home;

  /// No description provided for @checkIn.
  ///
  /// In vi, this message translates to:
  /// **'Vào ca'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In vi, this message translates to:
  /// **'Ra ca'**
  String get checkOut;

  /// No description provided for @slideToCheckIn.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để vào ca'**
  String get slideToCheckIn;

  /// No description provided for @slideToCheckOut.
  ///
  /// In vi, this message translates to:
  /// **'Trượt để ra ca'**
  String get slideToCheckOut;

  /// No description provided for @checkedInAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã vào ca lúc {time}'**
  String checkedInAt(String time);

  /// No description provided for @checkedOutAt.
  ///
  /// In vi, this message translates to:
  /// **'Đã ra ca lúc {time}'**
  String checkedOutAt(String time);

  /// No description provided for @shift.
  ///
  /// In vi, this message translates to:
  /// **'Ca làm'**
  String get shift;

  /// No description provided for @noShift.
  ///
  /// In vi, this message translates to:
  /// **'Chưa được xếp ca. Liên hệ HR.'**
  String get noShift;

  /// No description provided for @late.
  ///
  /// In vi, this message translates to:
  /// **'Đi trễ'**
  String get late;

  /// No description provided for @earlyDeparture.
  ///
  /// In vi, this message translates to:
  /// **'Về sớm'**
  String get earlyDeparture;

  /// No description provided for @autoClockedOut.
  ///
  /// In vi, this message translates to:
  /// **'Hệ thống tự ra ca'**
  String get autoClockedOut;

  /// No description provided for @leaveBalance.
  ///
  /// In vi, this message translates to:
  /// **'Số dư phép {year}'**
  String leaveBalance(String year);

  /// No description provided for @daysOf.
  ///
  /// In vi, this message translates to:
  /// **'{available}/{total} ngày'**
  String daysOf(String available, String total);

  /// No description provided for @noLeaveBalance.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số dư phép. HR cần đồng bộ số dư.'**
  String get noLeaveBalance;

  /// No description provided for @pendingApplications.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chờ duyệt: {count}'**
  String pendingApplications(String count);

  /// No description provided for @applyLeave.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ'**
  String get applyLeave;

  /// No description provided for @recentApplications.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ gần đây'**
  String get recentApplications;

  /// No description provided for @noApplications.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn nghỉ'**
  String get noApplications;

  /// No description provided for @statusPending.
  ///
  /// In vi, this message translates to:
  /// **'Chờ duyệt'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get statusRejected;

  /// No description provided for @recordPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get recordPresent;

  /// No description provided for @recordAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get recordAbsent;

  /// No description provided for @recordHalfDay.
  ///
  /// In vi, this message translates to:
  /// **'Nửa ngày'**
  String get recordHalfDay;

  /// No description provided for @recordOnLeave.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép'**
  String get recordOnLeave;

  /// No description provided for @recordHoliday.
  ///
  /// In vi, this message translates to:
  /// **'Ngày lễ'**
  String get recordHoliday;

  /// No description provided for @attendanceReport.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công'**
  String get attendanceReport;

  /// No description provided for @summaryPresent.
  ///
  /// In vi, this message translates to:
  /// **'Có mặt'**
  String get summaryPresent;

  /// No description provided for @summaryLate.
  ///
  /// In vi, this message translates to:
  /// **'Đi trễ'**
  String get summaryLate;

  /// No description provided for @summaryAbsent.
  ///
  /// In vi, this message translates to:
  /// **'Vắng'**
  String get summaryAbsent;

  /// No description provided for @summaryLeave.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép'**
  String get summaryLeave;

  /// No description provided for @summaryHours.
  ///
  /// In vi, this message translates to:
  /// **'Tổng giờ'**
  String get summaryHours;

  /// No description provided for @noRecords.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có dữ liệu chấm công trong tháng'**
  String get noRecords;

  /// No description provided for @regularize.
  ///
  /// In vi, this message translates to:
  /// **'Giải trình'**
  String get regularize;

  /// No description provided for @regularizeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Giải trình công ngày {date}'**
  String regularizeTitle(String date);

  /// No description provided for @requestedClockIn.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào đề nghị'**
  String get requestedClockIn;

  /// No description provided for @requestedClockOut.
  ///
  /// In vi, this message translates to:
  /// **'Giờ ra đề nghị'**
  String get requestedClockOut;

  /// No description provided for @keepUnchanged.
  ///
  /// In vi, this message translates to:
  /// **'Để trống = giữ nguyên'**
  String get keepUnchanged;

  /// No description provided for @reason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get reason;

  /// No description provided for @submit.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get submit;

  /// No description provided for @regularizationSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi giải trình'**
  String get regularizationSent;

  /// No description provided for @regularizationSentBadge.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi giải trình'**
  String get regularizationSentBadge;

  /// No description provided for @myRequests.
  ///
  /// In vi, this message translates to:
  /// **'Giải trình của tôi'**
  String get myRequests;

  /// No description provided for @cancelRequest.
  ///
  /// In vi, this message translates to:
  /// **'Hủy yêu cầu'**
  String get cancelRequest;

  /// No description provided for @timeFormatHint.
  ///
  /// In vi, this message translates to:
  /// **'HH:mm'**
  String get timeFormatHint;

  /// No description provided for @invalidTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ không hợp lệ (HH:mm)'**
  String get invalidTime;

  /// No description provided for @atLeastOneTime.
  ///
  /// In vi, this message translates to:
  /// **'Nhập ít nhất giờ vào hoặc giờ ra'**
  String get atLeastOneTime;

  /// No description provided for @previousMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng trước'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In vi, this message translates to:
  /// **'Tháng sau'**
  String get nextMonth;

  /// No description provided for @monthTitle.
  ///
  /// In vi, this message translates to:
  /// **'Tháng {month}/{year}'**
  String monthTitle(String month, String year);

  /// No description provided for @activity.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động'**
  String get activity;

  /// No description provided for @upcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get upcoming;

  /// No description provided for @past.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua'**
  String get past;

  /// No description provided for @leaveType.
  ///
  /// In vi, this message translates to:
  /// **'Loại nghỉ'**
  String get leaveType;

  /// No description provided for @startDate.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get endDate;

  /// No description provided for @dateHint.
  ///
  /// In vi, this message translates to:
  /// **'YYYY-MM-DD'**
  String get dateHint;

  /// No description provided for @invalidDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày không hợp lệ (YYYY-MM-DD)'**
  String get invalidDate;

  /// No description provided for @endBeforeStart.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày phải sau hoặc bằng Từ ngày'**
  String get endBeforeStart;

  /// No description provided for @remainingDays.
  ///
  /// In vi, this message translates to:
  /// **'Còn {days} ngày'**
  String remainingDays(String days);

  /// No description provided for @noBalanceSynced.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có số dư'**
  String get noBalanceSynced;

  /// No description provided for @autoApproved.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt ngay, không cần chờ'**
  String get autoApproved;

  /// No description provided for @leaveSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn nghỉ, chờ duyệt'**
  String get leaveSent;

  /// No description provided for @leaveApproved.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ đã được duyệt'**
  String get leaveApproved;

  /// No description provided for @cancelLeave.
  ///
  /// In vi, this message translates to:
  /// **'Hủy đơn'**
  String get cancelLeave;

  /// No description provided for @leaveCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn nghỉ'**
  String get leaveCancelled;

  /// No description provided for @noLeaveTypes.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có loại nghỉ nào được mở. Liên hệ HR.'**
  String get noLeaveTypes;

  /// No description provided for @payslips.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương'**
  String get payslips;

  /// No description provided for @noPayslips.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có phiếu lương'**
  String get noPayslips;

  /// No description provided for @netPay.
  ///
  /// In vi, this message translates to:
  /// **'Thực nhận'**
  String get netPay;

  /// No description provided for @grossPay.
  ///
  /// In vi, this message translates to:
  /// **'Tổng thu nhập'**
  String get grossPay;

  /// No description provided for @totalDeductions.
  ///
  /// In vi, this message translates to:
  /// **'Tổng khấu trừ'**
  String get totalDeductions;

  /// No description provided for @basicSalary.
  ///
  /// In vi, this message translates to:
  /// **'Lương cơ bản'**
  String get basicSalary;

  /// No description provided for @workingDays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày công chuẩn'**
  String get workingDays;

  /// No description provided for @presentDays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đi làm'**
  String get presentDays;

  /// No description provided for @paidLeaveDays.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ có lương'**
  String get paidLeaveDays;

  /// No description provided for @unpaidLeaveDays.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ không lương'**
  String get unpaidLeaveDays;

  /// No description provided for @overtime.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca'**
  String get overtime;

  /// No description provided for @earnings.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản thu nhập'**
  String get earnings;

  /// No description provided for @deductions.
  ///
  /// In vi, this message translates to:
  /// **'Các khoản khấu trừ'**
  String get deductions;

  /// No description provided for @payDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trả lương'**
  String get payDate;

  /// No description provided for @payPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Kỳ lương {month}/{year}'**
  String payPeriod(String month, String year);

  /// No description provided for @lopDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Trừ ngày vắng'**
  String get lopDeduction;

  /// No description provided for @unpaidLeaveDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Trừ nghỉ không lương'**
  String get unpaidLeaveDeduction;

  /// No description provided for @loanDeduction.
  ///
  /// In vi, this message translates to:
  /// **'Trừ khoản vay'**
  String get loanDeduction;

  /// No description provided for @myLeaveRequests.
  ///
  /// In vi, this message translates to:
  /// **'Đơn nghỉ của tôi'**
  String get myLeaveRequests;

  /// No description provided for @notifications.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo'**
  String get notifications;

  /// No description provided for @companyNews.
  ///
  /// In vi, this message translates to:
  /// **'Tin công ty'**
  String get companyNews;

  /// No description provided for @noNotifications.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có thông báo'**
  String get noNotifications;

  /// No description provided for @noNews.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tin nào'**
  String get noNews;

  /// No description provided for @markAllRead.
  ///
  /// In vi, this message translates to:
  /// **'Đánh dấu đã đọc hết'**
  String get markAllRead;

  /// No description provided for @attachments.
  ///
  /// In vi, this message translates to:
  /// **'Tệp đính kèm'**
  String get attachments;

  /// No description provided for @highPriority.
  ///
  /// In vi, this message translates to:
  /// **'Quan trọng'**
  String get highPriority;

  /// No description provided for @documents.
  ///
  /// In vi, this message translates to:
  /// **'Giấy tờ'**
  String get documents;

  /// No description provided for @myDocuments.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ đã nộp'**
  String get myDocuments;

  /// No description provided for @noDocuments.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có giấy tờ nào'**
  String get noDocuments;

  /// No description provided for @letters.
  ///
  /// In vi, this message translates to:
  /// **'Thư từ công ty'**
  String get letters;

  /// No description provided for @letterJoining.
  ///
  /// In vi, this message translates to:
  /// **'Thư tiếp nhận'**
  String get letterJoining;

  /// No description provided for @letterExperience.
  ///
  /// In vi, this message translates to:
  /// **'Giấy xác nhận công tác'**
  String get letterExperience;

  /// No description provided for @letterNoc.
  ///
  /// In vi, this message translates to:
  /// **'Giấy không phản đối (NOC)'**
  String get letterNoc;

  /// No description provided for @expiresOn.
  ///
  /// In vi, this message translates to:
  /// **'Hết hạn {date}'**
  String expiresOn(String date);

  /// No description provided for @expired.
  ///
  /// In vi, this message translates to:
  /// **'Đã hết hạn'**
  String get expired;

  /// No description provided for @verified.
  ///
  /// In vi, this message translates to:
  /// **'Đã xác minh'**
  String get verified;

  /// No description provided for @cannotOpenFile.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được tệp'**
  String get cannotOpenFile;

  /// No description provided for @holidays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày lễ'**
  String get holidays;

  /// No description provided for @upcomingHolidays.
  ///
  /// In vi, this message translates to:
  /// **'Ngày lễ sắp tới'**
  String get upcomingHolidays;

  /// No description provided for @noHolidays.
  ///
  /// In vi, this message translates to:
  /// **'Không có ngày lễ nào trong 12 tháng tới'**
  String get noHolidays;

  /// No description provided for @holidayDays.
  ///
  /// In vi, this message translates to:
  /// **'{days} ngày'**
  String holidayDays(String days);

  /// No description provided for @unpaidHoliday.
  ///
  /// In vi, this message translates to:
  /// **'Không hưởng lương'**
  String get unpaidHoliday;

  /// No description provided for @seeAll.
  ///
  /// In vi, this message translates to:
  /// **'Xem tất cả'**
  String get seeAll;

  /// No description provided for @editContact.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thông tin liên hệ'**
  String get editContact;

  /// No description provided for @addressLine1.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ'**
  String get addressLine1;

  /// No description provided for @addressLine2.
  ///
  /// In vi, this message translates to:
  /// **'Địa chỉ (dòng 2)'**
  String get addressLine2;

  /// No description provided for @city.
  ///
  /// In vi, this message translates to:
  /// **'Tỉnh/Thành phố'**
  String get city;

  /// No description provided for @stateProvince.
  ///
  /// In vi, this message translates to:
  /// **'Quận/Huyện'**
  String get stateProvince;

  /// No description provided for @country.
  ///
  /// In vi, this message translates to:
  /// **'Quốc gia'**
  String get country;

  /// No description provided for @postalCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã bưu chính'**
  String get postalCode;

  /// No description provided for @emergencyContact.
  ///
  /// In vi, this message translates to:
  /// **'Người liên hệ khẩn cấp'**
  String get emergencyContact;

  /// No description provided for @emergencyName.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên'**
  String get emergencyName;

  /// No description provided for @emergencyRelationship.
  ///
  /// In vi, this message translates to:
  /// **'Quan hệ'**
  String get emergencyRelationship;

  /// No description provided for @emergencyPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại'**
  String get emergencyPhone;

  /// No description provided for @contactSaved.
  ///
  /// In vi, this message translates to:
  /// **'Đã lưu thông tin liên hệ'**
  String get contactSaved;

  /// No description provided for @invalidPhone.
  ///
  /// In vi, this message translates to:
  /// **'Số điện thoại không hợp lệ'**
  String get invalidPhone;

  /// No description provided for @tooLong.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa {max} ký tự'**
  String tooLong(String max);

  /// No description provided for @identityManagedByHr.
  ///
  /// In vi, this message translates to:
  /// **'Họ tên, email, ngân hàng và vị trí công việc do HR quản lý.'**
  String get identityManagedByHr;

  /// No description provided for @navReport.
  ///
  /// In vi, this message translates to:
  /// **'Bảng công'**
  String get navReport;

  /// No description provided for @navLeave.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ phép'**
  String get navLeave;

  /// No description provided for @profile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ'**
  String get profile;

  /// No description provided for @myProfile.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ của tôi'**
  String get myProfile;

  /// No description provided for @changePassword.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mật khẩu'**
  String get changePassword;

  /// No description provided for @onboarding1Title.
  ///
  /// In vi, this message translates to:
  /// **'Chấm công trên điện thoại'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In vi, this message translates to:
  /// **'Vào ca, ra ca và xem bảng công tháng ngay trên App.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In vi, this message translates to:
  /// **'Xin nghỉ, giải trình nhanh'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In vi, this message translates to:
  /// **'Gửi đơn nghỉ, giải trình công và theo dõi trạng thái duyệt.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In vi, this message translates to:
  /// **'Phiếu lương và giấy tờ'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In vi, this message translates to:
  /// **'Xem phiếu lương, giấy tờ và tin công ty mọi lúc.'**
  String get onboarding3Body;

  /// No description provided for @breakTime.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ giữa ca'**
  String get breakTime;

  /// No description provided for @startBreak.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu nghỉ'**
  String get startBreak;

  /// No description provided for @endBreak.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc nghỉ'**
  String get endBreak;

  /// No description provided for @onBreakSince.
  ///
  /// In vi, this message translates to:
  /// **'Đang nghỉ từ {time}'**
  String onBreakSince(String time);

  /// No description provided for @breakTotal.
  ///
  /// In vi, this message translates to:
  /// **'Đã nghỉ {hours} giờ'**
  String breakTotal(String hours);

  /// No description provided for @attachment.
  ///
  /// In vi, this message translates to:
  /// **'Tệp đính kèm'**
  String get attachment;

  /// No description provided for @addAttachment.
  ///
  /// In vi, this message translates to:
  /// **'Đính kèm ảnh/PDF (≤ 5 MB)'**
  String get addAttachment;

  /// No description provided for @removeAttachment.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ tệp'**
  String get removeAttachment;

  /// No description provided for @fileTooLarge.
  ///
  /// In vi, this message translates to:
  /// **'Tệp lớn hơn 5 MB'**
  String get fileTooLarge;

  /// No description provided for @fileTypeNotAllowed.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhận JPEG, PNG hoặc PDF'**
  String get fileTypeNotAllowed;

  /// No description provided for @uploading.
  ///
  /// In vi, this message translates to:
  /// **'Đang tải lên…'**
  String get uploading;

  /// No description provided for @tooManyRequests.
  ///
  /// In vi, this message translates to:
  /// **'Thao tác quá nhanh, vui lòng thử lại sau ít phút'**
  String get tooManyRequests;

  /// No description provided for @myOvertime.
  ///
  /// In vi, this message translates to:
  /// **'Tăng ca của tôi'**
  String get myOvertime;

  /// No description provided for @registerOvertime.
  ///
  /// In vi, this message translates to:
  /// **'Đăng ký tăng ca'**
  String get registerOvertime;

  /// No description provided for @overtimeRate.
  ///
  /// In vi, this message translates to:
  /// **'Hệ số'**
  String get overtimeRate;

  /// No description provided for @workDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày làm'**
  String get workDate;

  /// No description provided for @plannedHours.
  ///
  /// In vi, this message translates to:
  /// **'Số giờ dự kiến'**
  String get plannedHours;

  /// No description provided for @actualHours.
  ///
  /// In vi, this message translates to:
  /// **'Số giờ thực tế'**
  String get actualHours;

  /// No description provided for @confirmActualHours.
  ///
  /// In vi, this message translates to:
  /// **'Xác nhận giờ thực tế'**
  String get confirmActualHours;

  /// No description provided for @hoursRange.
  ///
  /// In vi, this message translates to:
  /// **'Từ 0,25 đến 24 giờ'**
  String get hoursRange;

  /// No description provided for @hoursShort.
  ///
  /// In vi, this message translates to:
  /// **'{hours} giờ'**
  String hoursShort(String hours);

  /// No description provided for @noOvertime.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có đơn tăng ca'**
  String get noOvertime;

  /// No description provided for @noOvertimeRates.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hệ số tăng ca nào. Liên hệ HR.'**
  String get noOvertimeRates;

  /// No description provided for @overtimeSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi đơn tăng ca, chờ quản lý duyệt'**
  String get overtimeSent;

  /// No description provided for @overtimeCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Đã hủy đơn tăng ca'**
  String get overtimeCancelled;

  /// No description provided for @approvals.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt đơn'**
  String get approvals;

  /// No description provided for @pendingForMe.
  ///
  /// In vi, this message translates to:
  /// **'Đơn chờ tôi duyệt: {count}'**
  String pendingForMe(String count);

  /// No description provided for @noPendingApprovals.
  ///
  /// In vi, this message translates to:
  /// **'Không có đơn nào chờ duyệt'**
  String get noPendingApprovals;

  /// No description provided for @approve.
  ///
  /// In vi, this message translates to:
  /// **'Duyệt'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In vi, this message translates to:
  /// **'Từ chối'**
  String get reject;

  /// No description provided for @commentsOptional.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú (không bắt buộc)'**
  String get commentsOptional;

  /// No description provided for @approvedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã duyệt'**
  String get approvedDone;

  /// No description provided for @rejectedDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã từ chối'**
  String get rejectedDone;

  /// No description provided for @ssoLogin.
  ///
  /// In vi, this message translates to:
  /// **'Đăng nhập bằng tài khoản công ty'**
  String get ssoLogin;

  /// No description provided for @orPassword.
  ///
  /// In vi, this message translates to:
  /// **'hoặc đăng nhập bằng mật khẩu'**
  String get orPassword;

  /// No description provided for @ssoFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không đăng nhập được qua trình duyệt'**
  String get ssoFailed;

  /// No description provided for @editLeave.
  ///
  /// In vi, this message translates to:
  /// **'Sửa đơn nghỉ'**
  String get editLeave;

  /// No description provided for @leaveUpdated.
  ///
  /// In vi, this message translates to:
  /// **'Đã cập nhật đơn nghỉ'**
  String get leaveUpdated;

  /// No description provided for @aiAssistant.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI'**
  String get aiAssistant;

  /// No description provided for @aiSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi về quy định, quy trình, hướng dẫn nội bộ'**
  String get aiSubtitle;

  /// No description provided for @aiPrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Không nhập thông tin cá nhân hay dữ liệu mật.'**
  String get aiPrivacyNote;

  /// No description provided for @aiAttachWarning.
  ///
  /// In vi, this message translates to:
  /// **'Tài liệu được gửi tới dịch vụ AI bên ngoài (OpenAI). Không đính kèm tài liệu chứa dữ liệu cá nhân hay mật.'**
  String get aiAttachWarning;

  /// No description provided for @aiAskHint.
  ///
  /// In vi, this message translates to:
  /// **'Nhập câu hỏi…'**
  String get aiAskHint;

  /// No description provided for @aiAnswering.
  ///
  /// In vi, this message translates to:
  /// **'Đang trả lời…'**
  String get aiAnswering;

  /// No description provided for @aiNewConversation.
  ///
  /// In vi, this message translates to:
  /// **'Cuộc trò chuyện mới'**
  String get aiNewConversation;

  /// No description provided for @aiStop.
  ///
  /// In vi, this message translates to:
  /// **'Dừng'**
  String get aiStop;

  /// No description provided for @aiSend.
  ///
  /// In vi, this message translates to:
  /// **'Gửi'**
  String get aiSend;

  /// No description provided for @aiRetry.
  ///
  /// In vi, this message translates to:
  /// **'Hỏi lại'**
  String get aiRetry;

  /// No description provided for @aiUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý AI chưa sẵn sàng. Vui lòng thử lại sau.'**
  String get aiUnavailable;

  /// No description provided for @aiNoErpData.
  ///
  /// In vi, this message translates to:
  /// **'Trợ lý không đọc dữ liệu chấm công hay hồ sơ của bạn.'**
  String get aiNoErpData;

  /// No description provided for @aiSuggestion1.
  ///
  /// In vi, this message translates to:
  /// **'Quy trình xin nghỉ phép năm như thế nào?'**
  String get aiSuggestion1;

  /// No description provided for @aiSuggestion2.
  ///
  /// In vi, this message translates to:
  /// **'Quy định làm thêm giờ của công ty?'**
  String get aiSuggestion2;

  /// No description provided for @aiSuggestion3.
  ///
  /// In vi, this message translates to:
  /// **'Khi quên chấm công thì phải làm gì?'**
  String get aiSuggestion3;

  /// No description provided for @aiTooManyFiles.
  ///
  /// In vi, this message translates to:
  /// **'Tối đa 6 tệp cho một câu hỏi'**
  String get aiTooManyFiles;

  /// No description provided for @aiFileType.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ nhận ảnh png/jpg/webp và tài liệu xlsx/docx/sql/csv/json/md (không nhận PDF)'**
  String get aiFileType;

  /// No description provided for @aiFileSize.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh tối đa 5 MB, tài liệu tối đa 25 MB'**
  String get aiFileSize;

  /// No description provided for @aiStopped.
  ///
  /// In vi, this message translates to:
  /// **'Đã dừng'**
  String get aiStopped;

  /// No description provided for @language.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo ngôn ngữ của máy'**
  String get languageSystem;

  /// No description provided for @aiConsentTitle.
  ///
  /// In vi, this message translates to:
  /// **'Gửi câu hỏi cho dịch vụ AI bên ngoài?'**
  String get aiConsentTitle;

  /// No description provided for @aiConsentBody.
  ///
  /// In vi, this message translates to:
  /// **'Câu hỏi và tệp bạn đính kèm sẽ được gửi tới dịch vụ AI bên thứ ba (OpenAI, qua Specom AI) để tạo câu trả lời. Trợ lý không đọc dữ liệu chấm công hay hồ sơ của bạn. Đừng nhập thông tin cá nhân hay dữ liệu mật.'**
  String get aiConsentBody;

  /// No description provided for @aiConsentAccept.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get aiConsentAccept;

  /// No description provided for @privacyPolicy.
  ///
  /// In vi, this message translates to:
  /// **'Chính sách quyền riêng tư'**
  String get privacyPolicy;

  /// No description provided for @clockInAt.
  ///
  /// In vi, this message translates to:
  /// **'Vào: {where}'**
  String clockInAt(String where);

  /// No description provided for @clockOutAt.
  ///
  /// In vi, this message translates to:
  /// **'Ra: {where}'**
  String clockOutAt(String where);

  /// No description provided for @clockMethodGps.
  ///
  /// In vi, this message translates to:
  /// **'GPS ±{meters} m'**
  String clockMethodGps(String meters);

  /// No description provided for @clockMethodGpsNoAccuracy.
  ///
  /// In vi, this message translates to:
  /// **'GPS'**
  String get clockMethodGpsNoAccuracy;

  /// No description provided for @clockMethodQr.
  ///
  /// In vi, this message translates to:
  /// **'QR'**
  String get clockMethodQr;

  /// No description provided for @clockMethodManual.
  ///
  /// In vi, this message translates to:
  /// **'Không có vị trí'**
  String get clockMethodManual;

  /// No description provided for @openMap.
  ///
  /// In vi, this message translates to:
  /// **'Xem trên bản đồ'**
  String get openMap;

  /// No description provided for @cannotOpenMap.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được bản đồ'**
  String get cannotOpenMap;

  /// No description provided for @forgotCodeSubtitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhập email công ty. Chúng tôi sẽ gửi mã 6 số để đặt lại mật khẩu.'**
  String get forgotCodeSubtitle;

  /// No description provided for @sendCode.
  ///
  /// In vi, this message translates to:
  /// **'Gửi mã'**
  String get sendCode;

  /// No description provided for @codeSentTo.
  ///
  /// In vi, this message translates to:
  /// **'Nếu {email} có tài khoản, mã 6 số đã được gửi tới email này. Mã có hiệu lực 10 phút.'**
  String codeSentTo(String email);

  /// No description provided for @resetCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã 6 số'**
  String get resetCode;

  /// No description provided for @invalidResetCode.
  ///
  /// In vi, this message translates to:
  /// **'Mã gồm đúng 6 chữ số'**
  String get invalidResetCode;

  /// No description provided for @resendCode.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã'**
  String get resendCode;

  /// No description provided for @resendCodeIn.
  ///
  /// In vi, this message translates to:
  /// **'Gửi lại mã sau {seconds} giây'**
  String resendCodeIn(int seconds);

  /// No description provided for @resetPassword.
  ///
  /// In vi, this message translates to:
  /// **'Đặt lại mật khẩu'**
  String get resetPassword;

  /// No description provided for @passwordResetDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã đặt lại mật khẩu. Hãy đăng nhập bằng mật khẩu mới.'**
  String get passwordResetDone;

  /// No description provided for @changeEmail.
  ///
  /// In vi, this message translates to:
  /// **'Đổi email'**
  String get changeEmail;

  /// No description provided for @errorUnexpected.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra'**
  String get errorUnexpected;

  /// No description provided for @errorUnexpectedStatus.
  ///
  /// In vi, this message translates to:
  /// **'Đã có lỗi xảy ra ({status})'**
  String errorUnexpectedStatus(String status);

  /// No description provided for @errorNoConnection.
  ///
  /// In vi, this message translates to:
  /// **'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.'**
  String get errorNoConnection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
