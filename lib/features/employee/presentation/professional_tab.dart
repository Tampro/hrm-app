import 'package:attendance/features/employee/presentation/profile_fields.dart';
import 'package:material_ui/material_ui.dart';

class ProfessionalTab extends StatelessWidget {
  const ProfessionalTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProfileFields(rows: (l, s) {
        final e = s.employee.value;
        return [
          (l.employeeNo, e?.employeeNo),
          (l.designation, e?.designation?.name),
          (l.department, e?.department?.name),
          (l.branch, e?.branch?.name),
          (l.reportsTo, e?.reportsTo?.name),
          (l.employmentType, e?.employmentType),
          (l.dateOfJoining, e?.dateOfJoining),
        ];
      }),
    );
  }
}
