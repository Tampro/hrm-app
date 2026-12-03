import 'package:attendance/features/employee/presentation/profile_fields.dart';
import 'package:material_ui/material_ui.dart';

class PersonalTab extends StatelessWidget {
  const PersonalTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProfileFields(rows: (l, s) {
        final e = s.employee.value;
        return [
          (l.fullName, s.displayName),
          (l.email, e?.email ?? s.user.value?.username),
          (l.phone, e?.phone),
          (l.dateOfBirth, e?.dateOfBirth),
          (l.gender, e?.gender),
          (l.address, e?.address),
          (l.emergencyContact, [
            e?.contact.emergencyName,
            e?.contact.emergencyRelationship,
            e?.contact.emergencyPhone,
          ].whereType<String>().where((v) => v.isNotEmpty).join(' · ')),
        ];
      }),
    );
  }
}
