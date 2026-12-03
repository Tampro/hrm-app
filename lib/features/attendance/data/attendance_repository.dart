import '../../../core/network/api_client.dart';
import 'attendance_models.dart';

/// Self-service attendance (`/attendance/me/*`, permission ATTENDANCE_SELF).
/// The employee is always taken from the token.
class AttendanceRepository {
  AttendanceRepository(this._api);

  final ApiClient _api;

  Future<TodayAttendance> today() async => TodayAttendance.fromJson(
      await _api.get<Map<String, dynamic>>('/attendance/me/today'));

  /// Once per day, at the company's current time. With a [location] the
  /// punch is recorded as GPS, otherwise MANUAL (APP-BE-06).
  Future<AttendanceRecord> clockIn({String? notes, ClockLocation? location}) async =>
      AttendanceRecord.fromJson(await _api.post<Map<String, dynamic>>('/attendance/me/clock-in',
          body: clockBody(notes: notes, location: location)));

  Future<AttendanceRecord> clockOut({String? notes, ClockLocation? location}) async =>
      AttendanceRecord.fromJson(await _api.post<Map<String, dynamic>>('/attendance/me/clock-out',
          body: clockBody(notes: notes, location: location)));

  static Map<String, dynamic> clockBody({String? notes, ClockLocation? location}) => {
        if (notes != null) 'notes': notes,
        'method': location == null ? 'MANUAL' : 'GPS',
        if (location != null) ...{
          'latitude': location.latitude,
          'longitude': location.longitude,
          if (location.accuracyM != null) 'accuracyM': location.accuracyM,
        },
      };

  /// Needs an open clock-in (ATT_056); one break at a time (ATT_066).
  Future<AttendanceRecord> breakStart() async =>
      AttendanceRecord.fromJson(await _api.post<Map<String, dynamic>>('/attendance/me/break-start'));

  /// ATT_067 when no break is open.
  Future<AttendanceRecord> breakEnd() async =>
      AttendanceRecord.fromJson(await _api.post<Map<String, dynamic>>('/attendance/me/break-end'));

  /// [month] is `YYYY-MM`; null = the current month (APP-BE-03).
  Future<MyMonth> myMonth({String? month}) async => MyMonth.fromJson(
      await _api.get<Map<String, dynamic>>('/attendance/me/records',
          query: {if (month != null) 'month': month}));

  /// Newest first (APP-BE-02).
  Future<List<Regularization>> myRegularizations({String? status, int size = 50}) async {
    final page = await _api.get<Map<String, dynamic>>('/attendance/me/regularizations',
        query: {'size': size, if (status != null) 'status': status});
    return [
      for (final r in (page['content'] as List? ?? const []))
        Regularization.fromJson(Map<String, dynamic>.from(r as Map)),
    ];
  }

  /// [requestedClockIn]/[requestedClockOut] are `HH:mm`; null = unchanged.
  Future<Regularization> requestRegularization({
    required String attendanceRecordId,
    String? requestedClockIn,
    String? requestedClockOut,
    required String reason,
  }) async =>
      Regularization.fromJson(await _api.post<Map<String, dynamic>>(
          '/attendance/me/regularizations',
          body: {
            'attendanceRecordId': int.parse(attendanceRecordId),
            if (requestedClockIn != null) 'requestedClockIn': requestedClockIn,
            if (requestedClockOut != null) 'requestedClockOut': requestedClockOut,
            'reason': reason,
          }));

  /// Only while PENDING.
  Future<void> deleteRegularization(String id) =>
      _api.delete<dynamic>('/attendance/me/regularizations/$id');
}
