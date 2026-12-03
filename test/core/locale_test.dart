import 'package:attendance/core/i18n/locale_controller.dart';
import 'package:attendance/core/network/api_client.dart';
import 'package:attendance/core/storage/token_storage.dart';
import 'package:attendance/features/settings/presentation/language_page.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(Get.reset);

  test('follows the device; unsupported device languages fall back to Vietnamese', () async {
    expect((LocaleController(MemoryLocaleStore(), deviceLanguage: () => 'ko')..load()).languageCode, 'ko');
    final fr = LocaleController(MemoryLocaleStore(), deviceLanguage: () => 'fr');
    await fr.load();
    expect(fr.languageCode, 'vi');
    expect(fr.locale, isNull, reason: 'no choice: Flutter resolves the device locale');
  });

  test('a choice is saved, read back, and cleared by "same as the device"', () async {
    final store = MemoryLocaleStore();
    final c = LocaleController(store, deviceLanguage: () => 'vi');
    await c.choose('en');
    expect((store.value, c.languageCode, c.locale), ('en', 'en', const Locale('en')));

    final next = LocaleController(store, deviceLanguage: () => 'vi');
    await next.load();
    expect(next.languageCode, 'en', reason: 'kept between launches');

    await next.choose(null);
    expect((store.value, next.languageCode), (null, 'vi'));

    await next.choose('fr');
    expect(next.choice.value, isNull, reason: 'unsupported codes are ignored');
  });

  test('Accept-Language follows the app language', () async {
    final store = MemoryLocaleStore()..value = 'ko';
    registerDependencies(tokens: MemoryTokenStorage(), localeStore: store);
    await Get.find<LocaleController>().load();
    expect(Get.find<ApiClient>().languageCode, 'ko');
    await Get.find<LocaleController>().choose('en');
    expect(Get.find<ApiClient>().languageCode, 'en');
  });

  testWidgets('choosing a language re-renders the screen in it', (tester) async {
    final c = Get.put(LocaleController(MemoryLocaleStore(), deviceLanguage: () => 'vi'));
    await c.load();
    await tester.pumpWidget(Obx(() => MaterialApp(
          locale: c.locale ?? const Locale('vi'),
          localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LanguagePage(),
        )));
    await tester.pumpAndSettle();
    expect(find.text('Ngôn ngữ'), findsOneWidget);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Same as the device'), findsOneWidget);

    await tester.tap(find.text('한국어'));
    await tester.pumpAndSettle();
    expect(find.text('언어'), findsOneWidget);
  });
}
