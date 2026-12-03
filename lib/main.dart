import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';

import 'core/config/env.dart';
import 'core/i18n/locale_controller.dart';
import 'core/device/location_service.dart';
import 'core/network/api_client.dart';
import 'core/storage/token_storage.dart';
import 'core/ui/app_theme.dart';
import 'features/ai_chat/ai_chat_controller.dart';
import 'features/ai_chat/ai_consent.dart';
import 'features/ai_chat/data/ai_chat_repository.dart';
import 'features/approvals/data/team_leave_repository.dart';
import 'features/approvals/data/team_regularization_repository.dart';
import 'features/attendance/data/attendance_repository.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/oidc_auth.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/auth/session_controller.dart';
import 'features/employee/data/employee_repository.dart';
import 'features/holidays/data/holiday_repository.dart';
import 'features/leave/data/leave_repository.dart';
import 'features/media/data/media_repository.dart';
import 'features/notifications/data/notification_repository.dart';
import 'features/notifications/data/push_service.dart';
import 'features/notifications/presentation/notifications_page.dart';
import 'features/attendance/presentation/report_page.dart';
import 'features/leave/presentation/my_leave_page.dart';
import 'features/overtime/data/overtime_repository.dart';
import 'features/overtime/presentation/overtime_page.dart';
import 'features/payroll/presentation/payslip_pages.dart';
import 'features/payroll/data/payslip_repository.dart';
import 'l10n/gen/app_localizations.dart';
import 'features/app/presentation/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var push = false;
  try {
    // android/app/google-services.json (git-ignored); without it push is off.
    await Firebase.initializeApp();
    push = true;
  } catch (e) {
    debugPrint('push: Firebase not initialised: $e');
  }
  registerDependencies(tokens: SecureTokenStorage(), push: push);
  // The saved language applies from the first frame.
  await Get.find<LocaleController>().load();
  runApp(const MyApp());
}

/// Builds the object graph once; tests pass their own [tokens] / [api].
void registerDependencies({
  required TokenStorage tokens,
  ApiClient? api,
  bool push = false,
  LocaleStore? localeStore,
  AiConsent? aiConsent,
}) {
  final client = api ??
      ApiClient(
        baseUrl: Env.apiBaseUrl,
        tokens: tokens,
        languageCode: LocaleController.fallback,
      );
  final language = Get.put(LocaleController(localeStore ?? SecureLocaleStore()), permanent: true);
  client.onSessionExpired = _onSessionExpired;
  final oidc = Env.oidcIssuer.isEmpty ? null : OidcAuth(OidcConfig(issuer: Env.oidcIssuer), tokens);
  client.oidcRefresher = oidc?.refresh;
  Get.put<ApiClient>(client, permanent: true);
  Get.put(AttendanceRepository(client), permanent: true);
  Get.put(LeaveRepository(client), permanent: true);
  Get.put(PayslipRepository(client), permanent: true);
  Get.put(NotificationRepository(client), permanent: true);
  Get.put(EmployeeRepository(client), permanent: true);
  Get.put(HolidayRepository(client), permanent: true);
  Get.put(MediaRepository(client), permanent: true);
  Get.put(OvertimeRepository(client), permanent: true);
  Get.put(TeamLeaveRepository(client), permanent: true);
  Get.put(TeamRegularizationRepository(client), permanent: true);
  Get.put<LocationService>(GeolocatorLocationService(), permanent: true);
  Get.put(
    SessionController(
      AuthRepository(client, tokens, oidc),
      Get.find<EmployeeRepository>(),
      push
          ? PushService(DeviceRegistry(client), onForeground: _onPushForeground, onOpen: _openPush)
          : null,
    ),
    permanent: true,
  );
  // Backend messages (Accept-Language) and the push locale follow the app language.
  language.onChanged = (code) {
    client.languageCode = code;
    if (Get.isRegistered<SessionController>()) Get.find<SessionController>().languageChanged(code);
  };
  Get.put(aiConsent ?? AiConsent(), permanent: true);
  Get.put(AiChatController(AiChatRepository(client), Get.find<SessionController>()), permanent: true);
}

/// A push while the app is open: show it; the bell badge refreshes on Home.
void _onPushForeground(PushPayload p) {
  final text = [p.title, p.body].whereType<String>().where((s) => s.isNotEmpty).join(' — ');
  if (text.isNotEmpty) showError(text);
}

/// A tapped push opens the matching screen (deep link by refType/type).
void _openPush(PushPayload p) {
  switch (targetOf(p)) {
    case PushTarget.leave:
      Get.to(() => const MyLeavePage());
    case PushTarget.overtime:
      Get.to(() => const OvertimePage());
    case PushTarget.corrections:
      Get.to(() => const ReportPage());
    case PushTarget.payslips:
      Get.to(() => const PayslipListPage());
    case PushTarget.notifications:
      Get.to(() => const NotificationsPage());
  }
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
    // material_ui's MaterialApp, not GetMaterialApp: GetMaterialApp builds
    // package:flutter/material types (ThemeData, ScaffoldMessenger) that are
    // distinct from material_ui's. GetX keeps DI and navigation through its
    // navigator key and observer (Get.to/off/back, Get.context).
    final language = Get.find<LocaleController>();
    return Obx(() => MaterialApp(
      locale: language.locale,
      navigatorKey: Get.key,
      navigatorObservers: [GetObserver()],
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData(scaffoldBackgroundColor: Colors.white),
      // material_ui: one list covers Flutter, Material and Cupertino strings.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      // GetX's page routes and action_slider still import
      // package:flutter/material.dart: bridge Theme and MaterialLocalizations
      // for them until they migrate.
      // ignore: deprecated_member_use
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      supportedLocales: AppLocalizations.supportedLocales,
      // Vietnamese unless the device asks for English or Korean.
      localeResolutionCallback: (locale, supported) => supported.firstWhere(
        (s) => s.languageCode == locale?.languageCode,
        orElse: () => const Locale('vi'),
      ),
      home: const SplashPage(),
    ));
  }
}
