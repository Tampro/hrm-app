import '../../../core/network/api_client.dart';
import 'employee.dart';

class EmployeeRepository {
  EmployeeRepository(this._api);

  final ApiClient _api;

  /// Needs `EMPLOYEE_SELF`; 404 when the account has no employee profile.
  Future<Employee> me() async =>
      Employee.fromJson(await _api.get<Map<String, dynamic>>('/employees/me'));
}
