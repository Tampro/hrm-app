import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/locale_controller.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Each language is named in itself, so it can be found from any language.
const languageNames = {'vi': 'Tiếng Việt', 'en': 'English', 'ko': '한국어'};

/// Profile → Language: follow the device, or Vietnamese / English / Korean.
/// Applies at once (screens, backend messages) and is kept between launches.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final c = Get.find<LocaleController>();
    return Scaffold(
      appBar: AppBar(title: Text(l.language), centerTitle: true, elevation: 0),
      body: Obx(() {
        final choice = c.choice.value;
        Widget option(String? code, String title, {String? subtitle}) => TestId(
              TestIds.languageOption(code ?? 'system'),
              child: ListTile(
                leading: Icon(
                  choice == code ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: AppColors.accent,
                ),
                title: Text(title),
                subtitle: subtitle == null ? null : Text(subtitle),
                onTap: () => c.choose(code),
              ),
            );
        return ListView(children: [
          option(null, l.languageSystem, subtitle: languageNames[c.languageCode]),
          const Divider(height: 1),
          for (final code in LocaleController.supported) option(code, languageNames[code]!),
        ]);
      }),
    );
  }
}
