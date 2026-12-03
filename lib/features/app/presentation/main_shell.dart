import 'package:material_ui/material_ui.dart';

import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../attendance/presentation/home_page.dart';
import '../../attendance/presentation/report_page.dart';
import '../../employee/presentation/profile_page.dart';
import '../../leave/presentation/my_leave_page.dart';

/// The signed-in app: four tabs at the bottom.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget tab(String id, String label, IconData icon) =>
        TestId(id, child: Tab(text: label, icon: Icon(icon)));
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: const TabBarView(
          physics: NeverScrollableScrollPhysics(),
          children: [HomePage(), ReportPage(), MyLeavePage(), ProfilePage()],
        ),
        bottomNavigationBar: SafeArea(
          child: TabBar(
            labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontSize: 12),
            unselectedLabelColor: Colors.black54,
            labelColor: AppColors.accent,
            indicatorColor: AppColors.accent,
            tabs: [
              tab(TestIds.navHome, l.home, Icons.home),
              tab(TestIds.navReport, l.navReport, Icons.calendar_month),
              tab(TestIds.navActivity, l.navLeave, Icons.beach_access),
              tab(TestIds.navProfile, l.profile, Icons.person),
            ],
          ),
        ),
      ),
    );
  }
}
