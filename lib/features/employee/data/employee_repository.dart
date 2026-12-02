import '../../../core/network/api_client.dart';
import 'employee.dart';

class EmployeeRepository {
  EmployeeRepository(this._api);

  final ApiClient _api;

  /// Needs `EMPLOYEE_SELF`; 404 when the account has no employee profile.
  Future<Employee> me() async =>
      Employee.fromJson(await _api.get<Map<String, dynamic>>('/employees/me'));

  /// My documents with time-limited view/download links (APP-BE-05).
  Future<List<EmployeeDocument>> myDocuments() async => [
        for (final d in await _api.get<List<dynamic>>('/employees/me/documents'))
          EmployeeDocument.fromJson(Map<String, dynamic>.from(d as Map)),
      ];

  /// PDF generated for my own profile; [lang] vi (default) or en.
  Future<List<int>> letter(LetterType type, {String? lang}) =>
      _api.getBytes('/employees/me/letters/${type.name}', query: {if (lang != null) 'lang': lang});
}
