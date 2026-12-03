import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/config/env.dart';
import '../../../core/ui/open_link.dart';
import '../../../core/ui/test_ids.dart';
import '../../../core/ui/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/presentation/change_password_page.dart';
import '../../auth/presentation/login_page.dart';
import '../../auth/session_controller.dart';
import '../../payroll/presentation/payslip_pages.dart';
import '../../approvals/presentation/approvals_page.dart';
import '../../settings/presentation/language_page.dart';
import 'edit_contact_page.dart';
import 'my_profile_page.dart';

/// Profile tab: who I am, my profile, contact edit, payslips, password, logout.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = Get.find<SessionController>();
    Widget item(String id, String label, IconData icon, Widget Function() page) => TestId(
          id,
          child: ListTile(
            leading: Icon(icon, color: AppColors.accent),
            title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () => Get.to(page),
          ),
        );
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(l.profile, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: [
          Container(
            color: const Color.fromARGB(255, 243, 240, 240),
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: ListTile(
              leading: const CircleAvatar(radius: 30, child: Icon(Icons.person, size: 30)),
              title: TestId(TestIds.profileName,
                  child: Obx(() => Text(session.displayName, style: const TextStyle(fontWeight: FontWeight.bold)))),
              subtitle: TestId(TestIds.profileDesignation,
                  child: Obx(() => Text(session.employee.value?.designation?.name ?? ''))),
              trailing: TestId(
                TestIds.profileLogout,
                child: TextButton(
                  onPressed: () => _confirmLogout(context, l, session),
                  child: Text(l.logout,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color.fromARGB(255, 171, 6, 6))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          item(TestIds.profileEdit, l.editContact, Icons.edit, () => const EditContactPage()),
          item(TestIds.profileMyProfile, l.myProfile, Icons.badge, () => const MyProfilePage()),
          item(TestIds.profilePayslips, l.payslips, Icons.receipt_long, () => const PayslipListPage()),
          if (canApproveTeam(session))
            item(TestIds.profileApprovals, l.approvals, Icons.fact_check, () => const ApprovalsPage()),
          item(TestIds.profileChangePassword, l.changePassword, Icons.lock, () => const ChangePasswordPage()),
          item(TestIds.profileLanguage, l.language, Icons.language, () => const LanguagePage()),
          if (Env.privacyPolicyUrl.isNotEmpty)
            TestId(
              TestIds.profilePrivacy,
              child: ListTile(
                leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.accent),
                title: Text(l.privacyPolicy, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: const Icon(Icons.open_in_new, color: Colors.grey),
                onTap: () => openLink(Env.privacyPolicyUrl),
              ),
            ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, AppLocalizations l, SessionController session) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Material(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.logoutConfirm,
                    textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 20),
                TestId(
                  TestIds.logoutConfirm,
                  child: PrimaryButton(
                    label: l.logout,
                    onPressed: () async {
                      await session.logout();
                      Get.offAll(() => const LoginPage());
                    },
                  ),
                ),
                const SizedBox(height: 10),
                TestId(
                  TestIds.logoutCancel,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l.cancel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
