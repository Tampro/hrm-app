import '../../../core/network/api_client.dart';
import 'overtime_models.dart';

List<OvertimeRequest> _page(Map<String, dynamic> page) => [
      for (final r in (page['content'] as List? ?? const []))
        OvertimeRequest.fromJson(Map<String, dynamic>.from(r as Map)),
    ];

/// Overtime (APP-BE-13): mine (OVERTIME_SELF) and my direct reports'
/// (OVERTIME_APPROVE_TEAM).
class OvertimeRepository {
  OvertimeRepository(this._api);

  final ApiClient _api;

  /// Active rates I can choose.
  Future<List<OvertimeRate>> rates() async => [
        for (final r in await _api.get<List<dynamic>>('/attendance/me/overtime/rates'))
          OvertimeRate.fromJson(Map<String, dynamic>.from(r as Map)),
      ];

  Future<List<OvertimeRequest>> mine({String? status, int size = 50}) async => _page(await _api
      .get<Map<String, dynamic>>('/attendance/me/overtime/requests', query: {'size': size, if (status != null) 'status': status}));

  /// [workDate] is `YYYY-MM-DD`; [plannedHours] 0.25–24.
  Future<OvertimeRequest> register({
    required String rateId,
    required String workDate,
    required double plannedHours,
    required String reason,
  }) async =>
      OvertimeRequest.fromJson(await _api.post<Map<String, dynamic>>('/attendance/me/overtime/requests', body: {
        'rateId': int.parse(rateId),
        'workDate': workDate,
        'plannedHours': plannedHours,
        'reason': reason,
      }));

  /// While PENDING.
  Future<OvertimeRequest> confirmActualHours(String id, double actualHours) async => OvertimeRequest.fromJson(
      await _api.put<Map<String, dynamic>>('/attendance/me/overtime/requests/$id/actual-hours',
          body: {'actualHours': actualHours}));

  /// While PENDING.
  Future<void> cancel(String id) => _api.delete<dynamic>('/attendance/me/overtime/requests/$id');

  Future<List<OvertimeRequest>> team({String status = 'PENDING', int size = 50}) async => _page(
      await _api.get<Map<String, dynamic>>('/attendance/team/overtime/requests', query: {'status': status, 'size': size}));

  /// ATT_065 not my direct report; ATT_020 already decided.
  Future<void> approve(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/overtime/requests/$id/approve', body: {if (comments != null) 'comments': comments});

  Future<void> reject(String id, {String? comments}) =>
      _api.put<dynamic>('/attendance/team/overtime/requests/$id/reject', body: {if (comments != null) 'comments': comments});
}
