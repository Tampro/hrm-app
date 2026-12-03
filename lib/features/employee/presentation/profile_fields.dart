import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../l10n/gen/app_localizations.dart';
import '../../auth/session_controller.dart';

/// A read-only list of `label: value` rows of my profile; '—' when empty.
class ProfileFields extends StatelessWidget {
  const ProfileFields({super.key, required this.rows});

  final List<(String, String?)> Function(AppLocalizations l, SessionController s) rows;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final session = Get.find<SessionController>();
    return Obx(() {
      final error = session.employeeError.value;
      final items = rows(l, session);
      return ListView(
        padding: const EdgeInsets.all(15),
        children: [
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(l.noEmployeeProfile,
                  style: const TextStyle(color: Colors.redAccent)),
            ),
          for (final (label, value) in items) ...[
            ListTile(
              title: Text(label,
                  style: const TextStyle(color: Colors.grey, fontSize: 15)),
              subtitle: Text(
                (value == null || value.isEmpty) ? '—' : value,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
            const Divider(),
          ],
        ],
      );
    });
  }
}
