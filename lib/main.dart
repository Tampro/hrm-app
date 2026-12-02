import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';

import 'core/config/env.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/ui/app_theme.dart';
import 'features/attendance/data/attendance_repository.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/session_controller.dart';
import 'features/employee/data/employee_repository.dart';
import 'features/holidays/data/holiday_repository.dart';
import 'features/leave/data/leave_repository.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/payroll/data/payslip_repository.dart';
import 'l10n/gen/app_localizations.dart';
import 'view/splashscreen/splashscreen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  registerDependencies(tokens: SecureTokenStorage());
  runApp(const MyApp());
}

/// Builds the object graph once; tests pass their own [tokens] / [api].
void registerDependencies({required TokenStorage tokens, ApiClient? api}) {
  final client = api ??
      ApiClient(
        baseUrl: Env.apiBaseUrl,
        tokens: tokens,
        languageCode: Get.deviceLocale?.languageCode ?? 'vi',
      );
  client.onSessionExpired = _onSessionExpired;
  Get.put<ApiClient>(client, permanent: true);
  Get.put(AttendanceRepository(client), permanent: true);
  Get.put(LeaveRepository(client), permanent: true);
  Get.put(PayslipRepository(client), permanent: true);
  Get.put(NotificationRepository(client), permanent: true);
  Get.put(EmployeeRepository(client), permanent: true);
  Get.put(HolidayRepository(client), permanent: true);
  Get.put(
    SessionController(
      AuthRepository(client, tokens),
      Get.find<EmployeeRepository>(),
    ),
    permanent: true,
  );
}

void _onSessionExpired() {
  final session = Get.find<SessionController>();
  if (!session.isSignedIn) return;
  session.clear();
  Get.offAll(() => const LoginPage());
  final context = Get.context;
  if (context != null) showError(AppLocalizations.of(context).sessionExpired);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Vietnamese unless the device asks for English or Korean.
      localeResolutionCallback: (locale, supported) => supported.firstWhere(
        (s) => s.languageCode == locale?.languageCode,
        orElse: () => const Locale('vi'),
      ),
      home: const splashscreen(),
    );
  }
}
