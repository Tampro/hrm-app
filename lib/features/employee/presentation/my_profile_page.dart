import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'documents_tab.dart';
import 'personal_tab.dart';
import 'professional_tab.dart';

/// My profile: personal, professional and documents tabs.
class MyProfilePage extends StatelessWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.myProfile, style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
          bottom: TabBar(
            labelColor: Colors.black,
            tabs: [
              TestId(TestIds.myProfilePersonal, child: Tab(text: l.personal)),
              TestId(TestIds.myProfileProfessional, child: Tab(text: l.professional)),
              TestId(TestIds.myProfileDocuments, child: Tab(text: l.documents)),
            ],
          ),
        ),
        body: const TabBarView(children: [PersonalTab(), ProfessionalTab(), DocumentsTab()]),
      ),
    );
  }
}
