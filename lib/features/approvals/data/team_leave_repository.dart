import '../../../core/network/api_client.dart';
import '../../leave/data/leave_models.dart';

/// Leave requests of my direct reports (APP-BE-09, LEAVE_APPROVE_TEAM).
/// "Manager" = the employee in their reportsTo field; one approval level.
class TeamLeaveRepository {
  TeamLeaveRepository(this._api);

  final ApiClient _api;

  Future<List<LeaveApplication>> pending({int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/attendance/team/leave/applications',
        query: {'status': 'PENDING', 'size': size});
    return [
      for (final a in (page['content'] as List? ?? const []))
        LeaveApplication.fromJson(Map<String, dynamic>.from(a as Map)),
    ];
  }

  /// ATT_039 not my direct report; ATT_020 already decided.
  Future<void> approve(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/leave/applications/$id/approve', body: {if (comments != null) 'comments': comments});

  Future<void> reject(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/leave/applications/$id/reject', body: {if (comments != null) 'comments': comments});
}
