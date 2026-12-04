// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'T-ERP';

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
  String get email => '이메일';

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

  @override
  String get home => '홈';

  @override
  String get checkIn => '출근';

  @override
  String get checkOut => '퇴근';

  @override
  String get slideToCheckIn => '밀어서 출근';

  @override
  String get slideToCheckOut => '밀어서 퇴근';

  @override
  String checkedInAt(String time) {
    return '$time에 출근했습니다';
  }

  @override
  String checkedOutAt(String time) {
    return '$time에 퇴근했습니다';
  }

  @override
  String get shift => '근무조';

  @override
  String get noShift => '배정된 근무조가 없습니다. 인사팀에 문의하세요.';

  @override
  String get late => '지각';

  @override
  String get earlyDeparture => '조퇴';

  @override
  String get autoClockedOut => '시스템 자동 퇴근';

  @override
  String leaveBalance(String year) {
    return '$year년 휴가 잔여';
  }

  @override
  String daysOf(String available, String total) {
    return '$available/$total일';
  }

  @override
  String get noLeaveBalance => '휴가 잔여가 없습니다. 인사팀의 동기화가 필요합니다.';

  @override
  String pendingApplications(String count) {
    return '대기 중인 신청: $count';
  }

  @override
  String get applyLeave => '휴가 신청';

  @override
  String get recentApplications => '최근 휴가 신청';

  @override
  String get noApplications => '휴가 신청이 없습니다';

  @override
  String get statusPending => '대기';

  @override
  String get statusApproved => '승인';

  @override
  String get statusRejected => '반려';

  @override
  String get recordPresent => '출근';

  @override
  String get recordAbsent => '결근';

  @override
  String get recordHalfDay => '반차';

  @override
  String get recordOnLeave => '휴가';

  @override
  String get recordHoliday => '공휴일';

  @override
  String get attendanceReport => '근태';

  @override
  String get summaryPresent => '출근';

  @override
  String get summaryLate => '지각';

  @override
  String get summaryAbsent => '결근';

  @override
  String get summaryLeave => '휴가';

  @override
  String get summaryHours => '총 시간';

  @override
  String get noRecords => '이번 달 근태 기록이 없습니다';

  @override
  String get regularize => '정정 요청';

  @override
  String regularizeTitle(String date) {
    return '$date 근태 정정';
  }

  @override
  String get requestedClockIn => '요청 출근 시간';

  @override
  String get requestedClockOut => '요청 퇴근 시간';

  @override
  String get keepUnchanged => '비워 두면 변경 없음';

  @override
  String get reason => '사유';

  @override
  String get submit => '제출';

  @override
  String get regularizationSent => '정정 요청을 보냈습니다';

  @override
  String get regularizationSentBadge => '요청됨';

  @override
  String get myRequests => '내 정정 요청';

  @override
  String get cancelRequest => '요청 취소';

  @override
  String get timeFormatHint => 'HH:mm';

  @override
  String get invalidTime => '잘못된 시간 (HH:mm)';

  @override
  String get atLeastOneTime => '출근 또는 퇴근 시간을 입력하세요';

  @override
  String get previousMonth => '이전 달';

  @override
  String get nextMonth => '다음 달';

  @override
  String monthTitle(String month, String year) {
    return '$year년 $month월';
  }

  @override
  String get activity => '활동';

  @override
  String get upcoming => '예정';

  @override
  String get past => '지난';

  @override
  String get leaveType => '휴가 유형';

  @override
  String get startDate => '시작일';

  @override
  String get endDate => '종료일';

  @override
  String get dateHint => 'YYYY-MM-DD';

  @override
  String get invalidDate => '잘못된 날짜 (YYYY-MM-DD)';

  @override
  String get endBeforeStart => '종료일은 시작일 이후여야 합니다';

  @override
  String remainingDays(String days) {
    return '$days일 남음';
  }

  @override
  String get noBalanceSynced => '잔여 없음';

  @override
  String get autoApproved => '즉시 승인';

  @override
  String get leaveSent => '휴가 신청을 보냈습니다';

  @override
  String get leaveApproved => '휴가가 승인되었습니다';

  @override
  String get cancelLeave => '신청 취소';

  @override
  String get leaveCancelled => '휴가 신청을 취소했습니다';

  @override
  String get noLeaveTypes => '신청 가능한 휴가 유형이 없습니다. 인사팀에 문의하세요.';

  @override
  String get payslips => '급여 명세서';

  @override
  String get noPayslips => '급여 명세서가 없습니다';

  @override
  String get netPay => '실수령액';

  @override
  String get grossPay => '총 지급액';

  @override
  String get totalDeductions => '총 공제액';

  @override
  String get basicSalary => '기본급';

  @override
  String get workingDays => '근무일수';

  @override
  String get presentDays => '출근일수';

  @override
  String get paidLeaveDays => '유급 휴가';

  @override
  String get unpaidLeaveDays => '무급 휴가';

  @override
  String get overtime => '초과 근무';

  @override
  String get earnings => '지급 항목';

  @override
  String get deductions => '공제 항목';

  @override
  String get payDate => '지급일';

  @override
  String payPeriod(String month, String year) {
    return '$year년 $month월 급여';
  }

  @override
  String get lopDeduction => '결근 공제';

  @override
  String get unpaidLeaveDeduction => '무급 휴가 공제';

  @override
  String get loanDeduction => '대출 공제';

  @override
  String get myLeaveRequests => '내 휴가 신청';

  @override
  String get notifications => '알림';

  @override
  String get companyNews => '회사 소식';

  @override
  String get noNotifications => '알림이 없습니다';

  @override
  String get noNews => '소식이 없습니다';

  @override
  String get markAllRead => '모두 읽음';

  @override
  String get attachments => '첨부 파일';

  @override
  String get highPriority => '중요';

  @override
  String get documents => '서류';

  @override
  String get myDocuments => '제출 서류';

  @override
  String get noDocuments => '서류가 없습니다';

  @override
  String get letters => '회사 발급 문서';

  @override
  String get letterJoining => '입사 확인서';

  @override
  String get letterExperience => '경력 증명서';

  @override
  String get letterNoc => '이의 없음 확인서 (NOC)';

  @override
  String expiresOn(String date) {
    return '$date 만료';
  }

  @override
  String get expired => '만료됨';

  @override
  String get verified => '확인됨';

  @override
  String get cannotOpenFile => '파일을 열 수 없습니다';

  @override
  String get holidays => '공휴일';

  @override
  String get upcomingHolidays => '다가오는 공휴일';

  @override
  String get noHolidays => '향후 12개월간 공휴일이 없습니다';

  @override
  String holidayDays(String days) {
    return '$days일';
  }

  @override
  String get unpaidHoliday => '무급';

  @override
  String get seeAll => '전체 보기';

  @override
  String get editContact => '연락처 수정';

  @override
  String get addressLine1 => '주소';

  @override
  String get addressLine2 => '상세 주소';

  @override
  String get city => '시/도';

  @override
  String get stateProvince => '구/군';

  @override
  String get country => '국가';

  @override
  String get postalCode => '우편번호';

  @override
  String get emergencyContact => '비상 연락처';

  @override
  String get emergencyName => '이름';

  @override
  String get emergencyRelationship => '관계';

  @override
  String get emergencyPhone => '전화번호';

  @override
  String get contactSaved => '연락처를 저장했습니다';

  @override
  String get invalidPhone => '잘못된 전화번호';

  @override
  String tooLong(String max) {
    return '최대 $max자';
  }

  @override
  String get identityManagedByHr => '이름, 이메일, 은행 정보, 직무는 인사팀이 관리합니다.';

  @override
  String get navReport => '근태';

  @override
  String get navLeave => '휴가';

  @override
  String get profile => '프로필';

  @override
  String get myProfile => '내 프로필';

  @override
  String get changePassword => '비밀번호 변경';

  @override
  String get onboarding1Title => '휴대폰으로 출퇴근';

  @override
  String get onboarding1Body => '앱에서 출근·퇴근하고 월별 근태를 확인하세요.';

  @override
  String get onboarding2Title => '휴가·정정 요청을 간편하게';

  @override
  String get onboarding2Body => '휴가와 근태 정정을 신청하고 승인 상태를 확인하세요.';

  @override
  String get onboarding3Title => '급여 명세서와 서류';

  @override
  String get onboarding3Body => '급여 명세서, 서류, 회사 소식을 언제든 확인하세요.';

  @override
  String get breakTime => '휴게';

  @override
  String get startBreak => '휴게 시작';

  @override
  String get endBreak => '휴게 종료';

  @override
  String onBreakSince(String time) {
    return '$time부터 휴게 중';
  }

  @override
  String breakTotal(String hours) {
    return '휴게 $hours시간';
  }

  @override
  String get attachment => '첨부 파일';

  @override
  String get addAttachment => '이미지/PDF 첨부 (5MB 이하)';

  @override
  String get removeAttachment => '파일 제거';

  @override
  String get fileTooLarge => '파일이 5MB를 초과합니다';

  @override
  String get fileTypeNotAllowed => 'JPEG, PNG, PDF만 가능합니다';

  @override
  String get uploading => '업로드 중…';

  @override
  String get tooManyRequests => '요청이 너무 많습니다. 잠시 후 다시 시도하세요';

  @override
  String get myOvertime => '내 초과 근무';

  @override
  String get registerOvertime => '초과 근무 신청';

  @override
  String get overtimeRate => '배율';

  @override
  String get workDate => '근무일';

  @override
  String get plannedHours => '예정 시간';

  @override
  String get actualHours => '실제 시간';

  @override
  String get confirmActualHours => '실제 시간 확인';

  @override
  String get hoursRange => '0.25~24시간';

  @override
  String hoursShort(String hours) {
    return '$hours시간';
  }

  @override
  String get noOvertime => '초과 근무 신청이 없습니다';

  @override
  String get noOvertimeRates => '사용 가능한 초과 근무 배율이 없습니다. 인사팀에 문의하세요.';

  @override
  String get overtimeSent => '초과 근무 신청을 보냈습니다';

  @override
  String get overtimeCancelled => '초과 근무 신청을 취소했습니다';

  @override
  String get approvals => '승인';

  @override
  String pendingForMe(String count) {
    return '내 승인 대기: $count';
  }

  @override
  String get noPendingApprovals => '승인 대기 건이 없습니다';

  @override
  String get approve => '승인';

  @override
  String get reject => '반려';

  @override
  String get commentsOptional => '메모 (선택)';

  @override
  String get approvedDone => '승인했습니다';

  @override
  String get rejectedDone => '반려했습니다';

  @override
  String get ssoLogin => '회사 계정으로 로그인';

  @override
  String get orPassword => '또는 비밀번호로 로그인';

  @override
  String get ssoFailed => '브라우저 로그인에 실패했습니다';

  @override
  String get editLeave => '휴가 신청 수정';

  @override
  String get leaveUpdated => '휴가 신청을 수정했습니다';

  @override
  String get aiAssistant => 'AI 도우미';

  @override
  String get aiSubtitle => '사내 규정·절차·가이드 질문';

  @override
  String get aiPrivacyNote => '개인정보나 기밀 데이터를 입력하지 마세요.';

  @override
  String get aiAttachWarning =>
      '파일은 외부 AI 서비스(OpenAI)로 전송됩니다. 개인정보나 기밀이 담긴 문서는 첨부하지 마세요.';

  @override
  String get aiAskHint => '질문을 입력하세요…';

  @override
  String get aiAnswering => '답변 중…';

  @override
  String get aiNewConversation => '새 대화';

  @override
  String get aiStop => '중지';

  @override
  String get aiSend => '보내기';

  @override
  String get aiRetry => '다시 질문';

  @override
  String get aiUnavailable => 'AI 도우미를 아직 사용할 수 없습니다. 나중에 다시 시도하세요.';

  @override
  String get aiNoErpData => '도우미는 근태·프로필 데이터를 읽지 않습니다.';

  @override
  String get aiSuggestion1 => '연차 휴가 신청 절차는?';

  @override
  String get aiSuggestion2 => '회사 초과 근무 규정은?';

  @override
  String get aiSuggestion3 => '출근 체크를 잊었을 때는?';

  @override
  String get aiTooManyFiles => '질문당 최대 6개 파일';

  @override
  String get aiFileType =>
      'png/jpg/webp 이미지와 xlsx/docx/sql/csv/json/md 문서만 가능 (PDF 불가)';

  @override
  String get aiFileSize => '이미지 5MB, 문서 25MB 이하';

  @override
  String get aiStopped => '중지됨';

  @override
  String get language => '언어';

  @override
  String get languageSystem => '기기 언어 사용';

  @override
  String get aiConsentTitle => '외부 AI 서비스로 질문을 보낼까요?';

  @override
  String get aiConsentBody =>
      '질문과 첨부 파일은 답변 생성을 위해 외부 AI 서비스(Specom AI를 통한 OpenAI)로 전송됩니다. 도우미는 근태나 프로필 데이터를 읽지 않습니다. 개인정보나 기밀 데이터를 입력하지 마세요.';

  @override
  String get aiConsentAccept => '동의';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String clockInAt(String where) {
    return '출근: $where';
  }

  @override
  String clockOutAt(String where) {
    return '퇴근: $where';
  }

  @override
  String clockMethodGps(String meters) {
    return 'GPS ±${meters}m';
  }

  @override
  String get clockMethodGpsNoAccuracy => 'GPS';

  @override
  String get clockMethodQr => 'QR';

  @override
  String get clockMethodManual => '위치 없음';

  @override
  String get openMap => '지도에서 보기';

  @override
  String get cannotOpenMap => '지도를 열 수 없습니다';

  @override
  String get forgotCodeSubtitle => '회사 이메일을 입력하세요. 비밀번호 재설정용 6자리 코드를 보내 드립니다.';

  @override
  String get sendCode => '코드 보내기';

  @override
  String codeSentTo(String email) {
    return '$email에 계정이 있으면 6자리 코드가 전송되었습니다. 코드는 10분간 유효합니다.';
  }

  @override
  String get resetCode => '6자리 코드';

  @override
  String get invalidResetCode => '코드는 6자리 숫자입니다';

  @override
  String get resendCode => '코드 다시 보내기';

  @override
  String resendCodeIn(int seconds) {
    return '$seconds초 후 다시 보내기';
  }

  @override
  String get resetPassword => '비밀번호 재설정';

  @override
  String get passwordResetDone => '비밀번호가 재설정되었습니다. 새 비밀번호로 로그인하세요.';

  @override
  String get changeEmail => '이메일 변경';

  @override
  String get errorUnexpected => '오류가 발생했습니다';

  @override
  String errorUnexpectedStatus(String status) {
    return '오류가 발생했습니다 ($status)';
  }

  @override
  String get errorNoConnection => '서버에 연결할 수 없습니다. 네트워크를 확인한 후 다시 시도하세요.';
}
