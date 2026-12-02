// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'HRM';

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
  String get forgotSubtitle =>
      'Nhập email công ty. Chúng tôi sẽ gửi đường dẫn đặt lại mật khẩu.';

  @override
  String get email => 'Email';

  @override
  String get sendLink => 'Gửi đường dẫn';

  @override
  String get resetLinkSent =>
      'Nếu email tồn tại, đường dẫn đặt lại mật khẩu đã được gửi. Hãy mở email để đặt mật khẩu mới rồi đăng nhập lại.';

  @override
  String get backToLogin => 'Quay lại đăng nhập';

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
}
