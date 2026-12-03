import '../../../core/network/api_client.dart';
import 'leave_models.dart';

/// Self-service leave (`/attendance/me/leave*`). Reading needs ATTENDANCE_SELF;
/// applying needs LEAVE_SELF (APP-BE-01 / APP-BE-15). The employee is always
/// taken from the token.
class LeaveRepository {
  LeaveRepository(this._api);

  final ApiClient _api;

  /// Balances of the year, pending count and the 5 latest applications.
  Future<MyLeave> me() async =>
      MyLeave.fromJson(await _api.get<Map<String, dynamic>>('/attendance/me/leave'));

  /// Active types I can apply for, with my remaining days.
  Future<List<MyLeaveType>> types() async => [
        for (final t in await _api.get<List<dynamic>>('/attendance/me/leave/types'))
          MyLeaveType.fromJson(Map<String, dynamic>.from(t as Map)),
      ];

  /// Newest first.
  Future<List<LeaveApplication>> applications({String? status, int? year, int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/attendance/me/leave/applications',
        query: {'size': size, if (status != null) 'status': status, if (year != null) 'year': year});
    return [
      for (final a in (page['content'] as List? ?? const []))
        LeaveApplication.fromJson(Map<String, dynamic>.from(a as Map)),
    ];
  }

  /// Dates are `YYYY-MM-DD`. A type without approval is APPROVED at once.
  Future<LeaveApplication> apply({
    required String leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
    String? attachmentFileId,
  }) async =>
      LeaveApplication.fromJson(await _api.post<Map<String, dynamic>>(
          '/attendance/me/leave/applications',
          body: {
            'leaveTypeId': int.parse(leaveTypeId),
            'startDate': startDate,
            'endDate': endDate,
            'reason': reason,
            if (attachmentFileId != null) 'attachmentFileId': int.parse(attachmentFileId),
          }));

  /// Full replacement of one of my PENDING applications (ATT_020 once decided).
  Future<LeaveApplication> update(
    String id, {
    required String leaveTypeId,
    required String startDate,
    required String endDate,
    required String reason,
    String? attachmentFileId,
  }) async =>
      LeaveApplication.fromJson(await _api.put<Map<String, dynamic>>('/attendance/me/leave/applications/$id', body: {
        'leaveTypeId': int.parse(leaveTypeId),
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason,
        if (attachmentFileId != null) 'attachmentFileId': int.parse(attachmentFileId),
      }));

  /// Only while PENDING; releases the held days.
  Future<void> cancel(String id) => _api.delete<dynamic>('/attendance/me/leave/applications/$id');
}
