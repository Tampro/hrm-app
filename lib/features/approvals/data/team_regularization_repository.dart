import '../../../core/network/api_client.dart';
import '../../attendance/data/attendance_models.dart';

/// Correction requests of my direct reports (APP-BE-09, ATTENDANCE_APPROVE_TEAM).
class TeamRegularizationRepository {
  TeamRegularizationRepository(this._api);

  final ApiClient _api;

  Future<List<Regularization>> pending({int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/attendance/team/regularizations',
        query: {'status': 'PENDING', 'size': size});
    return [
      for (final r in (page['content'] as List? ?? const []))
        Regularization.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  }

  Future<void> approve(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/regularizations/$id/approve', body: {if (comments != null) 'comments': comments});

  Future<void> reject(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/regularizations/$id/reject', body: {if (comments != null) 'comments': comments});
}
