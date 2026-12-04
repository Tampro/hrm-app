// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'T-ERP';

  @override
  String get login => 'Đăng nhập';

  @override
  String get welcomeBack => 'Chào mừng trở lại';

  @override
  String get loginSubtitle => 'Đăng nhập bằng tài khoản công ty cấp';

  @override
  String get username => 'Email hoặc tên đăng nhập';

  @override
  String get password => 'Mật khẩu';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get fieldRequired => 'Vui lòng nhập thông tin này';

  @override
  String get invalidEmail => 'Email không hợp lệ';

  @override
  String get firstLoginTitle => 'Đổi mật khẩu lần đầu';

  @override
  String get firstLoginSubtitle =>
      'Tài khoản đang dùng mật khẩu tạm. Hãy đặt mật khẩu mới để tiếp tục.';

  @override
  String get temporaryPassword => 'Mật khẩu tạm';

  @override
  String get currentPassword => 'Mật khẩu hiện tại';

  @override
  String get newPassword => 'Mật khẩu mới';

  @override
  String get confirmPassword => 'Nhập lại mật khẩu mới';

  @override
  String get passwordTooShort => 'Mật khẩu tối thiểu 8 ký tự';

  @override
  String get passwordMismatch => 'Mật khẩu nhập lại không khớp';

  @override
  String get save => 'Lưu';

  @override
  String get continueLabel => 'Tiếp tục';

  @override
  String get forgotTitle => 'Quên mật khẩu';

  @override
  String get email => 'Email';

  @override
  String get logout => 'Đăng xuất';

  @override
  String get logoutConfirm => 'Bạn có chắc muốn đăng xuất?';

  @override
  String get cancel => 'Hủy';

  @override
  String get sessionExpired =>
      'Phiên đăng nhập đã hết hạn, vui lòng đăng nhập lại.';

  @override
  String get noEmployeeProfile =>
      'Tài khoản chưa gắn hồ sơ nhân viên. Liên hệ HR.';

  @override
  String get retry => 'Thử lại';

  @override
  String get passwordChanged => 'Đã đổi mật khẩu';

  @override
  String get employeeNo => 'Mã nhân viên';

  @override
  String get designation => 'Chức danh';

  @override
  String get department => 'Phòng ban';

  @override
  String get branch => 'Chi nhánh';

  @override
  String get reportsTo => 'Quản lý trực tiếp';

  @override
  String get dateOfJoining => 'Ngày vào làm';

  @override
  String get employmentType => 'Loại hợp đồng';

  @override
  String get phone => 'Số điện thoại';

  @override
  String get address => 'Địa chỉ';

  @override
  String get dateOfBirth => 'Ngày sinh';

  @override
  String get gender => 'Giới tính';

  @override
  String get fullName => 'Họ và tên';

  @override
  String get personal => 'Cá nhân';

  @override
  String get professional => 'Công việc';

  @override
  String get home => 'Trang chủ';

  @override
  String get checkIn => 'Vào ca';

  @override
  String get checkOut => 'Ra ca';

  @override
  String get slideToCheckIn => 'Trượt để vào ca';

  @override
  String get slideToCheckOut => 'Trượt để ra ca';

  @override
  String checkedInAt(String time) {
    return 'Đã vào ca lúc $time';
  }

  @override
  String checkedOutAt(String time) {
    return 'Đã ra ca lúc $time';
  }

  @override
  String get shift => 'Ca làm';

  @override
  String get noShift => 'Chưa được xếp ca. Liên hệ HR.';

  @override
  String get late => 'Đi trễ';

  @override
  String get earlyDeparture => 'Về sớm';

  @override
  String get autoClockedOut => 'Hệ thống tự ra ca';

  @override
  String leaveBalance(String year) {
    return 'Số dư phép $year';
  }

  @override
  String daysOf(String available, String total) {
    return '$available/$total ngày';
  }

  @override
  String get noLeaveBalance => 'Chưa có số dư phép. HR cần đồng bộ số dư.';

  @override
  String pendingApplications(String count) {
    return 'Đơn chờ duyệt: $count';
  }

  @override
  String get applyLeave => 'Xin nghỉ';

  @override
  String get recentApplications => 'Đơn nghỉ gần đây';

  @override
  String get noApplications => 'Chưa có đơn nghỉ';

  @override
  String get statusPending => 'Chờ duyệt';

  @override
  String get statusApproved => 'Đã duyệt';

  @override
  String get statusRejected => 'Từ chối';

  @override
  String get recordPresent => 'Có mặt';

  @override
  String get recordAbsent => 'Vắng';

  @override
  String get recordHalfDay => 'Nửa ngày';

  @override
  String get recordOnLeave => 'Nghỉ phép';

  @override
  String get recordHoliday => 'Ngày lễ';

  @override
  String get attendanceReport => 'Bảng công';

  @override
  String get summaryPresent => 'Có mặt';

  @override
  String get summaryLate => 'Đi trễ';

  @override
  String get summaryAbsent => 'Vắng';

  @override
  String get summaryLeave => 'Nghỉ phép';

  @override
  String get summaryHours => 'Tổng giờ';

  @override
  String get noRecords => 'Chưa có dữ liệu chấm công trong tháng';

  @override
  String get regularize => 'Giải trình';

  @override
  String regularizeTitle(String date) {
    return 'Giải trình công ngày $date';
  }

  @override
  String get requestedClockIn => 'Giờ vào đề nghị';

  @override
  String get requestedClockOut => 'Giờ ra đề nghị';

  @override
  String get keepUnchanged => 'Để trống = giữ nguyên';

  @override
  String get reason => 'Lý do';

  @override
  String get submit => 'Gửi';

  @override
  String get regularizationSent => 'Đã gửi giải trình';

  @override
  String get regularizationSentBadge => 'Đã gửi giải trình';

  @override
  String get myRequests => 'Giải trình của tôi';

  @override
  String get cancelRequest => 'Hủy yêu cầu';

  @override
  String get timeFormatHint => 'HH:mm';

  @override
  String get invalidTime => 'Giờ không hợp lệ (HH:mm)';

  @override
  String get atLeastOneTime => 'Nhập ít nhất giờ vào hoặc giờ ra';

  @override
  String get previousMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String monthTitle(String month, String year) {
    return 'Tháng $month/$year';
  }

  @override
  String get activity => 'Hoạt động';

  @override
  String get upcoming => 'Sắp tới';

  @override
  String get past => 'Đã qua';

  @override
  String get leaveType => 'Loại nghỉ';

  @override
  String get startDate => 'Từ ngày';

  @override
  String get endDate => 'Đến ngày';

  @override
  String get dateHint => 'YYYY-MM-DD';

  @override
  String get invalidDate => 'Ngày không hợp lệ (YYYY-MM-DD)';

  @override
  String get endBeforeStart => 'Đến ngày phải sau hoặc bằng Từ ngày';

  @override
  String remainingDays(String days) {
    return 'Còn $days ngày';
  }

  @override
  String get noBalanceSynced => 'Chưa có số dư';

  @override
  String get autoApproved => 'Duyệt ngay, không cần chờ';

  @override
  String get leaveSent => 'Đã gửi đơn nghỉ, chờ duyệt';

  @override
  String get leaveApproved => 'Đơn nghỉ đã được duyệt';

  @override
  String get cancelLeave => 'Hủy đơn';

  @override
  String get leaveCancelled => 'Đã hủy đơn nghỉ';

  @override
  String get noLeaveTypes => 'Chưa có loại nghỉ nào được mở. Liên hệ HR.';

  @override
  String get payslips => 'Phiếu lương';

  @override
  String get noPayslips => 'Chưa có phiếu lương';

  @override
  String get netPay => 'Thực nhận';

  @override
  String get grossPay => 'Tổng thu nhập';

  @override
  String get totalDeductions => 'Tổng khấu trừ';

  @override
  String get basicSalary => 'Lương cơ bản';

  @override
  String get workingDays => 'Ngày công chuẩn';

  @override
  String get presentDays => 'Ngày đi làm';

  @override
  String get paidLeaveDays => 'Nghỉ có lương';

  @override
  String get unpaidLeaveDays => 'Nghỉ không lương';

  @override
  String get overtime => 'Tăng ca';

  @override
  String get earnings => 'Các khoản thu nhập';

  @override
  String get deductions => 'Các khoản khấu trừ';

  @override
  String get payDate => 'Ngày trả lương';

  @override
  String payPeriod(String month, String year) {
    return 'Kỳ lương $month/$year';
  }

  @override
  String get lopDeduction => 'Trừ ngày vắng';

  @override
  String get unpaidLeaveDeduction => 'Trừ nghỉ không lương';

  @override
  String get loanDeduction => 'Trừ khoản vay';

  @override
  String get myLeaveRequests => 'Đơn nghỉ của tôi';

  @override
  String get notifications => 'Thông báo';

  @override
  String get companyNews => 'Tin công ty';

  @override
  String get noNotifications => 'Chưa có thông báo';

  @override
  String get noNews => 'Chưa có tin nào';

  @override
  String get markAllRead => 'Đánh dấu đã đọc hết';

  @override
  String get attachments => 'Tệp đính kèm';

  @override
  String get highPriority => 'Quan trọng';

  @override
  String get documents => 'Giấy tờ';

  @override
  String get myDocuments => 'Hồ sơ đã nộp';

  @override
  String get noDocuments => 'Chưa có giấy tờ nào';

  @override
  String get letters => 'Thư từ công ty';

  @override
  String get letterJoining => 'Thư tiếp nhận';

  @override
  String get letterExperience => 'Giấy xác nhận công tác';

  @override
  String get letterNoc => 'Giấy không phản đối (NOC)';

  @override
  String expiresOn(String date) {
    return 'Hết hạn $date';
  }

  @override
  String get expired => 'Đã hết hạn';

  @override
  String get verified => 'Đã xác minh';

  @override
  String get cannotOpenFile => 'Không mở được tệp';

  @override
  String get holidays => 'Ngày lễ';

  @override
  String get upcomingHolidays => 'Ngày lễ sắp tới';

  @override
  String get noHolidays => 'Không có ngày lễ nào trong 12 tháng tới';

  @override
  String holidayDays(String days) {
    return '$days ngày';
  }

  @override
  String get unpaidHoliday => 'Không hưởng lương';

  @override
  String get seeAll => 'Xem tất cả';

  @override
  String get editContact => 'Sửa thông tin liên hệ';

  @override
  String get addressLine1 => 'Địa chỉ';

  @override
  String get addressLine2 => 'Địa chỉ (dòng 2)';

  @override
  String get city => 'Tỉnh/Thành phố';

  @override
  String get stateProvince => 'Quận/Huyện';

  @override
  String get country => 'Quốc gia';

  @override
  String get postalCode => 'Mã bưu chính';

  @override
  String get emergencyContact => 'Người liên hệ khẩn cấp';

  @override
  String get emergencyName => 'Họ tên';

  @override
  String get emergencyRelationship => 'Quan hệ';

  @override
  String get emergencyPhone => 'Số điện thoại';

  @override
  String get contactSaved => 'Đã lưu thông tin liên hệ';

  @override
  String get invalidPhone => 'Số điện thoại không hợp lệ';

  @override
  String tooLong(String max) {
    return 'Tối đa $max ký tự';
  }

  @override
  String get identityManagedByHr =>
      'Họ tên, email, ngân hàng và vị trí công việc do HR quản lý.';

  @override
  String get navReport => 'Bảng công';

  @override
  String get navLeave => 'Nghỉ phép';

  @override
  String get profile => 'Hồ sơ';

  @override
  String get myProfile => 'Hồ sơ của tôi';

  @override
  String get changePassword => 'Đổi mật khẩu';

  @override
  String get onboarding1Title => 'Chấm công trên điện thoại';

  @override
  String get onboarding1Body =>
      'Vào ca, ra ca và xem bảng công tháng ngay trên App.';

  @override
  String get onboarding2Title => 'Xin nghỉ, giải trình nhanh';

  @override
  String get onboarding2Body =>
      'Gửi đơn nghỉ, giải trình công và theo dõi trạng thái duyệt.';

  @override
  String get onboarding3Title => 'Phiếu lương và giấy tờ';

  @override
  String get onboarding3Body =>
      'Xem phiếu lương, giấy tờ và tin công ty mọi lúc.';

  @override
  String get breakTime => 'Nghỉ giữa ca';

  @override
  String get startBreak => 'Bắt đầu nghỉ';

  @override
  String get endBreak => 'Kết thúc nghỉ';

  @override
  String onBreakSince(String time) {
    return 'Đang nghỉ từ $time';
  }

  @override
  String breakTotal(String hours) {
    return 'Đã nghỉ $hours giờ';
  }

  @override
  String get attachment => 'Tệp đính kèm';

  @override
  String get addAttachment => 'Đính kèm ảnh/PDF (≤ 5 MB)';

  @override
  String get removeAttachment => 'Bỏ tệp';

  @override
  String get fileTooLarge => 'Tệp lớn hơn 5 MB';

  @override
  String get fileTypeNotAllowed => 'Chỉ nhận JPEG, PNG hoặc PDF';

  @override
  String get uploading => 'Đang tải lên…';

  @override
  String get tooManyRequests =>
      'Thao tác quá nhanh, vui lòng thử lại sau ít phút';

  @override
  String get myOvertime => 'Tăng ca của tôi';

  @override
  String get registerOvertime => 'Đăng ký tăng ca';

  @override
  String get overtimeRate => 'Hệ số';

  @override
  String get workDate => 'Ngày làm';

  @override
  String get plannedHours => 'Số giờ dự kiến';

  @override
  String get actualHours => 'Số giờ thực tế';

  @override
  String get confirmActualHours => 'Xác nhận giờ thực tế';

  @override
  String get hoursRange => 'Từ 0,25 đến 24 giờ';

  @override
  String hoursShort(String hours) {
    return '$hours giờ';
  }

  @override
  String get noOvertime => 'Chưa có đơn tăng ca';

  @override
  String get noOvertimeRates => 'Chưa có hệ số tăng ca nào. Liên hệ HR.';

  @override
  String get overtimeSent => 'Đã gửi đơn tăng ca, chờ quản lý duyệt';

  @override
  String get overtimeCancelled => 'Đã hủy đơn tăng ca';

  @override
  String get approvals => 'Duyệt đơn';

  @override
  String pendingForMe(String count) {
    return 'Đơn chờ tôi duyệt: $count';
  }

  @override
  String get noPendingApprovals => 'Không có đơn nào chờ duyệt';

  @override
  String get approve => 'Duyệt';

  @override
  String get reject => 'Từ chối';

  @override
  String get commentsOptional => 'Ghi chú (không bắt buộc)';

  @override
  String get approvedDone => 'Đã duyệt';

  @override
  String get rejectedDone => 'Đã từ chối';

  @override
  String get ssoLogin => 'Đăng nhập bằng tài khoản công ty';

  @override
  String get orPassword => 'hoặc đăng nhập bằng mật khẩu';

  @override
  String get ssoFailed => 'Không đăng nhập được qua trình duyệt';

  @override
  String get editLeave => 'Sửa đơn nghỉ';

  @override
  String get leaveUpdated => 'Đã cập nhật đơn nghỉ';

  @override
  String get aiAssistant => 'Trợ lý AI';

  @override
  String get aiSubtitle => 'Hỏi về quy định, quy trình, hướng dẫn nội bộ';

  @override
  String get aiPrivacyNote => 'Không nhập thông tin cá nhân hay dữ liệu mật.';

  @override
  String get aiAttachWarning =>
      'Tài liệu được gửi tới dịch vụ AI bên ngoài (OpenAI). Không đính kèm tài liệu chứa dữ liệu cá nhân hay mật.';

  @override
  String get aiAskHint => 'Nhập câu hỏi…';

  @override
  String get aiAnswering => 'Đang trả lời…';

  @override
  String get aiNewConversation => 'Cuộc trò chuyện mới';

  @override
  String get aiStop => 'Dừng';

  @override
  String get aiSend => 'Gửi';

  @override
  String get aiRetry => 'Hỏi lại';

  @override
  String get aiUnavailable => 'Trợ lý AI chưa sẵn sàng. Vui lòng thử lại sau.';

  @override
  String get aiNoErpData =>
      'Trợ lý không đọc dữ liệu chấm công hay hồ sơ của bạn.';

  @override
  String get aiSuggestion1 => 'Quy trình xin nghỉ phép năm như thế nào?';

  @override
  String get aiSuggestion2 => 'Quy định làm thêm giờ của công ty?';

  @override
  String get aiSuggestion3 => 'Khi quên chấm công thì phải làm gì?';

  @override
  String get aiTooManyFiles => 'Tối đa 6 tệp cho một câu hỏi';

  @override
  String get aiFileType =>
      'Chỉ nhận ảnh png/jpg/webp và tài liệu xlsx/docx/sql/csv/json/md (không nhận PDF)';

  @override
  String get aiFileSize => 'Ảnh tối đa 5 MB, tài liệu tối đa 25 MB';

  @override
  String get aiStopped => 'Đã dừng';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo ngôn ngữ của máy';

  @override
  String get aiConsentTitle => 'Gửi câu hỏi cho dịch vụ AI bên ngoài?';

  @override
  String get aiConsentBody =>
      'Câu hỏi và tệp bạn đính kèm sẽ được gửi tới dịch vụ AI bên thứ ba (OpenAI, qua Specom AI) để tạo câu trả lời. Trợ lý không đọc dữ liệu chấm công hay hồ sơ của bạn. Đừng nhập thông tin cá nhân hay dữ liệu mật.';

  @override
  String get aiConsentAccept => 'Đồng ý';

  @override
  String get privacyPolicy => 'Chính sách quyền riêng tư';

  @override
  String clockInAt(String where) {
    return 'Vào: $where';
  }

  @override
  String clockOutAt(String where) {
    return 'Ra: $where';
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
  String get clockMethodManual => 'Không có vị trí';

  @override
  String get openMap => 'Xem trên bản đồ';

  @override
  String get cannotOpenMap => 'Không mở được bản đồ';

  @override
  String get forgotCodeSubtitle =>
      'Nhập email công ty. Chúng tôi sẽ gửi mã 6 số để đặt lại mật khẩu.';

  @override
  String get sendCode => 'Gửi mã';

  @override
  String codeSentTo(String email) {
    return 'Nếu $email có tài khoản, mã 6 số đã được gửi tới email này. Mã có hiệu lực 10 phút.';
  }

  @override
  String get resetCode => 'Mã 6 số';

  @override
  String get invalidResetCode => 'Mã gồm đúng 6 chữ số';

  @override
  String get resendCode => 'Gửi lại mã';

  @override
  String resendCodeIn(int seconds) {
    return 'Gửi lại mã sau $seconds giây';
  }

  @override
  String get resetPassword => 'Đặt lại mật khẩu';

  @override
  String get passwordResetDone =>
      'Đã đặt lại mật khẩu. Hãy đăng nhập bằng mật khẩu mới.';

  @override
  String get changeEmail => 'Đổi email';

  @override
  String get errorUnexpected => 'Đã có lỗi xảy ra';

  @override
  String errorUnexpectedStatus(String status) {
    return 'Đã có lỗi xảy ra ($status)';
  }

  @override
  String get errorNoConnection =>
      'Không kết nối được máy chủ. Kiểm tra mạng rồi thử lại.';
}
