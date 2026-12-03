import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/features/attendance/data/attendance_models.dart';
import 'package:attendance/features/attendance/data/attendance_repository.dart';
import 'package:attendance/features/attendance/home_controller.dart';
import 'package:attendance/features/attendance/report_controller.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Real `GET /attendance/me/today` answer of the test employee (2026-12-02).
final todayJson = {
  'date': '2026-12-02',
  'record': null,
  'shift': {
    'id': '7',
    'name': 'DEMO Ca hành chính',
    'startTime': '08:00:00',
    'endTime': '17:00:00',
    'gracePeriodMinutes': 10,
    'nightShift': false,
  },
  'canClockIn': true,
  'canClockOut': false,
};

class FakeAttendance implements AttendanceRepository {
  TodayAttendance current = TodayAttendance.fromJson(todayJson);
  ApiException? clockError;
  int clockIns = 0;
  ClockLocation? lastLocation;
  int breakStarts = 0;
  int breakEnds = 0;
  final months = <String?>[];

  @override
  Future<TodayAttendance> today() async => current;

  @override
  Future<AttendanceRecord> clockIn({String? notes, ClockLocation? location}) async {
    if (clockError != null) throw clockError!;
    clockIns++;
    lastLocation = location;
    final record = AttendanceRecord(id: '1', date: '2026-12-02', clockIn: '08:12:30', late: true);
    current = TodayAttendance(
        date: '2026-12-02', record: record, shift: current.shift, canClockOut: true);
    return record;
  }

  @override
  Future<AttendanceRecord> clockOut({String? notes, ClockLocation? location}) async => throw UnimplementedError();

  @override
  Future<AttendanceRecord> breakStart() async {
    breakStarts++;
    final r = current.record!;
    final record = AttendanceRecord(id: r.id, date: r.date, clockIn: r.clockIn, breakStart: '10:00:00');
    current = TodayAttendance(date: current.date, record: record, shift: current.shift, canClockOut: true);
    return record;
  }

  @override
  Future<AttendanceRecord> breakEnd() async {
    breakEnds++;
    final r = current.record!;
    final record = AttendanceRecord(id: r.id, date: r.date, clockIn: r.clockIn, breakHours: 0.5);
    current = TodayAttendance(date: current.date, record: record, shift: current.shift, canClockOut: true);
    return record;
  }

  @override
  Future<MyMonth> myMonth({String? month}) async {
    months.add(month);
    return MyMonth.fromJson({
      'year': 2026,
      'month': month == null ? 12 : int.parse(month.split('-')[1]),
      'summary': {'presentDays': 1, 'lateCount': 1, 'totalHours': 8.5},
      'days': [
        {'date': '2026-12-01', 'recordId': '40', 'clockIn': '08:12:00', 'status': 'PRESENT', 'late': true},
        {'date': '2026-12-02', 'recordId': null, 'status': 'ABSENT'},
      ],
    });
  }

  @override
  Future<List<Regularization>> myRegularizations({String? status, int size = 50}) async => [];

  @override
  Future<Regularization> requestRegularization({
    required String attendanceRecordId,
    String? requestedClockIn,
    String? requestedClockOut,
    required String reason,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteRegularization(String id) async {}
}

class FakeLeave implements LeaveRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<MyLeave> me() async => MyLeave.fromJson({
        'year': 2026,
        'balances': [
          {
            'leaveType': {'id': '1', 'name': 'DEMO Phép năm', 'color': '#2563EB'},
            'allocated': 12.0,
            'total': 12.0,
            'used': 0.0,
            'available': 12.0,
          },
        ],
        'pendingApplications': 0,
        'recentApplications': [],
      });
}

void main() {
  setUp(Get.reset);

  test('today parses shift and permissions', () {
    final t = TodayAttendance.fromJson(todayJson);
    expect(t.shift!.hours, '08:00 – 17:00');
    expect(t.canClockIn, isTrue);
    expect(t.record, isNull);
    expect(shortTime('08:12:30'), '08:12');
  });

  test('clock in re-reads today; the check-in time and late flag come from the server', () async {
    final attendance = FakeAttendance();
    final c = HomeController(attendance, FakeLeave());
    await c.load();
    expect(c.leave.value!.balances.single.available, 12);

    final ok = await c.clockIn();

    expect(ok, isTrue);
    expect(c.today.value!.record!.clockIn, '08:12:30');
    expect(c.today.value!.record!.late, isTrue);
    expect(c.today.value!.canClockIn, isFalse);
    expect(c.today.value!.canClockOut, isTrue);
  });

  test('a refused clock in shows the backend message and keeps the state', () async {
    final attendance = FakeAttendance()
      ..clockError = ApiException(code: 'ATT_020', message: 'Đã chấm công vào hôm nay', status: 409);
    final messages = <String>[];
    final c = HomeController(attendance, FakeLeave())..showMessage = messages.add;
    await c.load();

    final ok = await c.clockIn();

    expect(ok, isFalse);
    expect(messages, ['Đã chấm công vào hôm nay']);
    expect(c.today.value!.canClockIn, isTrue);
  });

  test('report loads the month as YYYY-MM and never goes past the current month', () async {
    final attendance = FakeAttendance();
    final c = ReportController(attendance, clock: () => DateTime(2026, 12, 2));
    await c.load();

    expect(attendance.months.last, '2026-12');
    expect(c.canGoNext, isFalse);
    expect(c.data.value!.days.first.canRegularize, isTrue);
    expect(c.data.value!.days.last.canRegularize, isFalse, reason: 'no record to correct');

    await c.previousMonth();
    expect(attendance.months.last, '2026-11');
    expect(c.canGoNext, isTrue);

    await c.previousMonth();
    expect(c.monthParam, '2026-10');
    await c.nextMonth();
    await c.nextMonth();
    await c.nextMonth();
    expect(c.monthParam, '2026-12', reason: 'stops at the current month');
  });

  test("report fills today's clock-in location from /me/today (APP-BE-06)", () async {
    final attendance = FakeAttendance()
      ..current = TodayAttendance.fromJson({
        'date': '2026-12-01',
        'record': {
          'id': '40',
          'date': '2026-12-01',
          'clockIn': '08:12:00',
          'clockInLocation': {'method': 'GPS', 'latitude': 10.776, 'longitude': 106.7, 'accuracyM': 12.4},
          'clockOutLocation': null,
        },
      });
    final c = ReportController(attendance, clock: () => DateTime(2026, 12, 1));
    await c.load();

    final day = c.data.value!.days.first;
    expect(day.clockInLocation!.method, 'GPS');
    expect(day.clockInLocation!.mapUri.toString(), contains('query=10.776%2C106.7'));
    expect(day.clockOutLocation, isNull);
    expect(c.data.value!.days.last.hasLocation, isFalse, reason: 'other days keep no location');

    await c.previousMonth();
    expect(c.data.value!.days.first.hasLocation, isFalse, reason: 'only the current month has today');
  });

  test('recorded location: MANUAL has no point, missing method is no location', () {
    final manual = RecordedLocation.tryParse({'method': 'MANUAL', 'latitude': null, 'longitude': null})!;
    expect(manual.hasPoint, isFalse);
    expect(manual.mapUri, isNull);
    expect(RecordedLocation.tryParse(null), isNull);
    expect(RecordedLocation.tryParse({'latitude': 1}), isNull);
  });

  test('leave type color falls back to blue when invalid', () {
    expect(LeaveTypeRef(id: '1', name: 'x', color: '#zzz').colorValue.toARGB32(), 0xFF3B82F6);
    expect(LeaveTypeRef(id: '1', name: 'x', color: '#2563EB').colorValue.toARGB32(), 0xFF2563EB);
  });
}
