// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'HRM';

  @override
  String get login => '로그인';

  @override
  String get welcomeBack => '다시 오신 것을 환영합니다';

  @override
  String get loginSubtitle => '회사에서 발급한 계정으로 로그인하세요';

  @override
  String get username => '이메일 또는 아이디';

  @override
  String get password => '비밀번호';

  @override
  String get forgotPassword => '비밀번호를 잊으셨나요?';

  @override
  String get fieldRequired => '필수 입력 항목입니다';

  @override
  String get invalidEmail => '이메일 형식이 올바르지 않습니다';

  @override
  String get firstLoginTitle => '최초 비밀번호 변경';

  @override
  String get firstLoginSubtitle => '임시 비밀번호를 사용 중입니다. 계속하려면 새 비밀번호를 설정하세요.';

  @override
  String get temporaryPassword => '임시 비밀번호';

  @override
  String get currentPassword => '현재 비밀번호';

  @override
  String get newPassword => '새 비밀번호';

  @override
  String get confirmPassword => '새 비밀번호 확인';

  @override
  String get passwordTooShort => '8자 이상 입력하세요';

  @override
  String get passwordMismatch => '비밀번호가 일치하지 않습니다';

  @override
  String get save => '저장';

  @override
  String get continueLabel => '계속';

  @override
  String get forgotTitle => '비밀번호 찾기';

  @override
  String get forgotSubtitle => '회사 이메일을 입력하세요. 비밀번호 재설정 링크를 보내드립니다.';

  @override
  String get email => '이메일';

  @override
  String get sendLink => '링크 보내기';

  @override
  String get resetLinkSent =>
      '등록된 이메일이면 재설정 링크가 발송되었습니다. 링크에서 새 비밀번호를 설정한 뒤 다시 로그인하세요.';

  @override
  String get backToLogin => '로그인으로 돌아가기';

  @override
  String get logout => '로그아웃';

  @override
  String get logoutConfirm => '로그아웃하시겠습니까?';

  @override
  String get cancel => '취소';

  @override
  String get sessionExpired => '세션이 만료되었습니다. 다시 로그인하세요.';

  @override
  String get noEmployeeProfile => '직원 정보가 연결되지 않은 계정입니다. 인사팀에 문의하세요.';

  @override
  String get retry => '다시 시도';

  @override
  String get passwordChanged => '비밀번호가 변경되었습니다';

  @override
  String get employeeNo => '사번';

  @override
  String get designation => '직위';

  @override
  String get department => '부서';

  @override
  String get branch => '지점';

  @override
  String get reportsTo => '직속 상사';

  @override
  String get dateOfJoining => '입사일';

  @override
  String get employmentType => '고용 형태';

  @override
  String get phone => '전화번호';

  @override
  String get address => '주소';

  @override
  String get dateOfBirth => '생년월일';

  @override
  String get gender => '성별';

  @override
  String get fullName => '이름';

  @override
  String get personal => '개인 정보';

  @override
  String get professional => '업무 정보';
}
