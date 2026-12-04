import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/features/auth/data/auth_repository.dart';
import 'package:attendance/features/auth/presentation/forgot_password_page.dart';
import 'package:attendance/features/auth/session_controller.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Response;
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> ok(Object? data) => {'result': true, 'data': data};

void main() {
  late DioAdapter adapter;
  late ApiClient api;

  setUp(() {
    final dio = Dio();
    adapter = DioAdapter(dio: dio);
    api = ApiClient(baseUrl: 'http://gw/api/v1', tokens: MemoryTokenStorage(), dio: dio);
  });

  tearDown(Get.reset);

  test('repository: request a code, then reset with it (APP-BE-10)', () async {
    final repo = AuthRepository(api, MemoryTokenStorage());
    adapter.onPost('/auth/forgot-password-otp', (s) => s.reply(200, ok(null)),
        data: {'email': 'an@example.com'});
    adapter.onPost('/auth/reset-password-otp', (s) => s.reply(200, ok(null)),
        data: {'email': 'an@example.com', 'otp': '123456', 'newPassword': 'NewPass#2026'});

    await repo.requestResetCode('an@example.com');
    await repo.resetPasswordWithCode('an@example.com', '123456', 'NewPass#2026');
  });

  test('repository: a wrong code surfaces AUTH_018 with the backend message', () async {
    final repo = AuthRepository(api, MemoryTokenStorage());
    adapter.onPost('/auth/reset-password-otp', (s) => s.reply(400, {
          'result': false,
          'code': 'AUTH_018',
          'message': 'Mã không đúng hoặc đã hết hạn.',
        }),
        data: Matchers.any);

    expect(
      () => repo.resetPasswordWithCode('an@example.com', '000000', 'NewPass#2026'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'AUTH_018')),
    );
  });

  bool? popped;

  Future<void> pumpPage(WidgetTester tester) async {
    popped = null;
    Get.put(SessionController(AuthRepository(api, MemoryTokenStorage()), EmployeeRepository(api)));
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('en'),
      scaffoldMessengerKey: scaffoldMessengerKey,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Builder(
          builder: (context) => TextButton(
              onPressed: () async => popped = await Navigator.of(context).push<bool>(MaterialPageRoute(
                  builder: (_) => const ForgotPasswordPage(resendAfter: Duration(seconds: 2)))),
              child: const Text('open')))),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String id) => find.descendant(
      of: find.byWidgetPredicate((w) => w is TestId && w.id == id), matching: find.byType(TextField));
  Finder button(String id) => find.byWidgetPredicate((w) => w is TestId && w.id == id);

  testWidgets('page: email step, then code + new password, with a resend countdown', (tester) async {
    adapter.onPost('/auth/forgot-password-otp', (s) => s.reply(200, ok(null)),
        data: {'email': 'an@example.com'});
    adapter.onPost('/auth/reset-password-otp', (s) => s.reply(200, ok(null)),
        data: {'email': 'an@example.com', 'otp': '123456', 'newPassword': 'NewPass#2026'});
    await pumpPage(tester);

    await tester.enterText(field('forgot_email'), 'not-an-email');
    await tester.tap(button('forgot_send'));
    await tester.pump();
    expect(find.text('Invalid email'), findsOneWidget);
    expect(field('forgot_code'), findsNothing, reason: 'an invalid email is not sent');

    await tester.enterText(field('forgot_email'), 'an@example.com');
    await tester.tap(button('forgot_send'));
    await tester.pumpAndSettle();
    expect(field('forgot_code'), findsOneWidget, reason: 'second step shown');
    expect(find.text('Resend code in 2s'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Resend code'), findsOneWidget);
    await tester.tap(button('forgot_resend'));
    await tester.pumpAndSettle();
    expect(find.text('Resend code in 2s'), findsOneWidget,
        reason: 'resent (the mock only answers this email) and the countdown restarts');
    await tester.pump(const Duration(seconds: 2));

    await tester.enterText(field('forgot_code'), '12ab3456789');
    expect(tester.widget<TextField>(field('forgot_code')).controller!.text, '123456',
        reason: 'digits only, at most 6');
    await tester.enterText(field('forgot_new_password'), 'NewPass#2026');
    await tester.enterText(field('forgot_confirm_password'), 'Different#1');
    await tester.tap(button('forgot_reset'));
    await tester.pump();
    expect(find.byType(ForgotPasswordPage), findsOneWidget, reason: 'mismatched passwords stay');

    await tester.enterText(field('forgot_confirm_password'), 'NewPass#2026');
    await tester.tap(button('forgot_reset'));
    await tester.pumpAndSettle();
    expect(popped, isTrue, reason: 'back to Login');
    expect(find.text('Your password has been reset. Log in with the new password.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
