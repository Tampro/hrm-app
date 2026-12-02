import '../../../core/network/api_client.dart';
import 'leave_models.dart';

/// Self-service leave. Applying for leave waits for APP-BE-01
/// (`POST /attendance/me/leave/applications`); only reading exists today.
class LeaveRepository {
  LeaveRepository(this._api);

  final ApiClient _api;

  Future<MyLeave> me() async =>
      MyLeave.fromJson(await _api.get<Map<String, dynamic>>('/attendance/me/leave'));
}
