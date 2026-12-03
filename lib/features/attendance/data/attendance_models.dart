/// Models of `/attendance/me/*`. Times are company-local `HH:mm:ss`
/// (`LocalTime`), dates `YYYY-MM-DD`.

/// `HH:mm:ss` → `HH:mm`; null/empty stays null.
String? shortTime(String? time) =>
    (time == null || time.length < 5) ? time : time.substring(0, 5);

class Shift {
  Shift({
    required this.id,
    required this.name,
    this.startTime,
    this.endTime,
    this.gracePeriodMinutes = 0,
    this.nightShift = false,
  });

  final String id;
  final String name;
  final String? startTime;
  final String? endTime;
  final int gracePeriodMinutes;
  final bool nightShift;

  /// `08:00 – 17:00`
  String get hours => '${shortTime(startTime) ?? '--:--'} – ${shortTime(endTime) ?? '--:--'}';

  factory Shift.fromJson(Map<String, dynamic> json) => Shift(
        id: '${json['id']}',
        name: (json['name'] as String?) ?? '',
        startTime: json['startTime'] as String?,
        endTime: json['endTime'] as String?,
        gracePeriodMinutes: (json['gracePeriodMinutes'] as num?)?.toInt() ?? 0,
        nightShift: json['nightShift'] == true,
      );
}

/// PRESENT, ABSENT, HALF_DAY, ON_LEAVE, HOLIDAY
class AttendanceRecord {
  AttendanceRecord({
    required this.id,
    required this.date,
    this.clockIn,
    this.clockOut,
    this.status,
    this.late = false,
    this.earlyDeparture = false,
    this.totalHours = 0,
    this.autoClockedOut = false,
    this.breakStart,
    this.breakHours = 0,
    this.clockInLocation,
    this.clockOutLocation,
  });

  final String id;
  final String date;
  final String? clockIn;
  final String? clockOut;
  final String? status;
  final bool late;
  final bool earlyDeparture;
  final double totalHours;
  final bool autoClockedOut;

  /// Set while I am on a break (APP-BE-07).
  final String? breakStart;

  /// Total break time of the day (record-only: not deducted from worked hours yet).
  final double breakHours;

  /// How and where I clocked in/out; null = not recorded (APP-BE-06).
  final RecordedLocation? clockInLocation;
  final RecordedLocation? clockOutLocation;

  bool get onBreak => breakStart != null;

  /// Clocked in and not out yet: breaks are possible.
  bool get isOpen => clockIn != null && clockOut == null;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) => AttendanceRecord(
        id: '${json['id']}',
        date: (json['date'] as String?) ?? '',
        clockIn: json['clockIn'] as String?,
        clockOut: json['clockOut'] as String?,
        status: json['status'] as String?,
        late: json['late'] == true,
        earlyDeparture: json['earlyDeparture'] == true,
        totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0,
        autoClockedOut: json['autoClockedOut'] == true,
        breakStart: json['breakStart'] as String?,
        breakHours: (json['breakHours'] as num?)?.toDouble() ?? 0,
        clockInLocation: RecordedLocation.tryParse(json['clockInLocation']),
        clockOutLocation: RecordedLocation.tryParse(json['clockOutLocation']),
      );
}

/// A clock-in/out as the server recorded it (APP-BE-06): the method, and the
/// point when the device sent one.
class RecordedLocation {
  const RecordedLocation({required this.method, this.latitude, this.longitude, this.accuracyM});

  /// GPS, QR or MANUAL.
  final String method;
  final double? latitude;
  final double? longitude;
  final double? accuracyM;

  bool get hasPoint => latitude != null && longitude != null;

  /// Opens in the maps app (or the browser) on both platforms.
  Uri? get mapUri => hasPoint
      ? Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': '$latitude,$longitude'})
      : null;

  static RecordedLocation? tryParse(Object? json) {
    if (json is! Map || json['method'] == null) return null;
    double? d(Object? v) => (v as num?)?.toDouble();
    return RecordedLocation(
      method: '${json['method']}',
      latitude: d(json['latitude']),
      longitude: d(json['longitude']),
      accuracyM: d(json['accuracyM']),
    );
  }
}

/// Where I clocked in/out (APP-BE-06, record-only: no geofence yet).
class ClockLocation {
  const ClockLocation({required this.latitude, required this.longitude, this.accuracyM});

  final double latitude;
  final double longitude;
  final double? accuracyM;
}

/// `GET /attendance/me/today`
class TodayAttendance {
  TodayAttendance({
    required this.date,
    this.record,
    this.shift,
    this.canClockIn = false,
    this.canClockOut = false,
  });

  final String date;
  final AttendanceRecord? record;
  final Shift? shift;
  final bool canClockIn;
  final bool canClockOut;

  factory TodayAttendance.fromJson(Map<String, dynamic> json) => TodayAttendance(
        date: (json['date'] as String?) ?? '',
        record: json['record'] is Map
            ? AttendanceRecord.fromJson(Map<String, dynamic>.from(json['record'] as Map))
            : null,
        shift: json['shift'] is Map
            ? Shift.fromJson(Map<String, dynamic>.from(json['shift'] as Map))
            : null,
        canClockIn: json['canClockIn'] == true,
        canClockOut: json['canClockOut'] == true,
      );
}

/// One day of `GET /attendance/me/records?month=` (APP-BE-03).
class MyDay {
  MyDay({
    required this.date,
    this.recordId,
    this.clockIn,
    this.clockOut,
    this.status,
    this.late = false,
    this.earlyDeparture = false,
    this.holiday = false,
    this.workedMinutes = 0,
    this.hasRegularization = false,
    this.clockInLocation,
    this.clockOutLocation,
  });

  final String date;
  final String? recordId;
  final String? clockIn;
  final String? clockOut;
  final String? status;
  final bool late;
  final bool earlyDeparture;
  final bool holiday;
  final int workedMinutes;
  final bool hasRegularization;

  /// Not in the month list yet (APP-BE-22); filled from `/me/today` for today.
  final RecordedLocation? clockInLocation;
  final RecordedLocation? clockOutLocation;

  bool get hasLocation => clockInLocation != null || clockOutLocation != null;

  /// This day with the locations of [record] (same day), when the day has none.
  MyDay withLocationsOf(AttendanceRecord? record) {
    if (record == null || record.date != date || hasLocation) return this;
    return MyDay(
      date: date,
      recordId: recordId,
      clockIn: clockIn,
      clockOut: clockOut,
      status: status,
      late: late,
      earlyDeparture: earlyDeparture,
      holiday: holiday,
      workedMinutes: workedMinutes,
      hasRegularization: hasRegularization,
      clockInLocation: record.clockInLocation,
      clockOutLocation: record.clockOutLocation,
    );
  }

  /// A regularization needs a record and no request already made for it.
  bool get canRegularize => recordId != null && !hasRegularization;

  factory MyDay.fromJson(Map<String, dynamic> json) => MyDay(
        date: (json['date'] as String?) ?? '',
        recordId: json['recordId']?.toString(),
        clockIn: json['clockIn'] as String?,
        clockOut: json['clockOut'] as String?,
        status: json['status'] as String?,
        late: json['late'] == true,
        earlyDeparture: json['earlyDeparture'] == true,
        holiday: json['holiday'] == true,
        workedMinutes: (json['workedMinutes'] as num?)?.toInt() ?? 0,
        hasRegularization: json['hasRegularization'] == true,
        clockInLocation: RecordedLocation.tryParse(json['clockInLocation']),
        clockOutLocation: RecordedLocation.tryParse(json['clockOutLocation']),
      );
}

class MyMonthSummary {
  MyMonthSummary({
    this.presentDays = 0,
    this.halfDays = 0,
    this.lateCount = 0,
    this.earlyDepartureCount = 0,
    this.absentDays = 0,
    this.leaveDays = 0,
    this.holidayDays = 0,
    this.totalHours = 0,
  });

  final int presentDays;
  final int halfDays;
  final int lateCount;
  final int earlyDepartureCount;
  final int absentDays;
  final int leaveDays;
  final int holidayDays;
  final double totalHours;

  factory MyMonthSummary.fromJson(Map<String, dynamic> json) {
    int n(String k) => (json[k] as num?)?.toInt() ?? 0;
    return MyMonthSummary(
      presentDays: n('presentDays'),
      halfDays: n('halfDays'),
      lateCount: n('lateCount'),
      earlyDepartureCount: n('earlyDepartureCount'),
      absentDays: n('absentDays'),
      leaveDays: n('leaveDays'),
      holidayDays: n('holidayDays'),
      totalHours: (json['totalHours'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// `GET /attendance/me/records?month=YYYY-MM`
class MyMonth {
  MyMonth({required this.year, required this.month, required this.summary, required this.days});

  final int year;
  final int month;
  final MyMonthSummary summary;
  final List<MyDay> days;

  factory MyMonth.fromJson(Map<String, dynamic> json) => MyMonth(
        year: (json['year'] as num).toInt(),
        month: (json['month'] as num).toInt(),
        summary: MyMonthSummary.fromJson(
            Map<String, dynamic>.from((json['summary'] as Map?) ?? const {})),
        days: [
          for (final d in (json['days'] as List? ?? const []))
            MyDay.fromJson(Map<String, dynamic>.from(d as Map)),
        ],
      );
}

/// `/attendance/me/regularizations` (APP-BE-02). Status PENDING/APPROVED/REJECTED.
class Regularization {
  Regularization({
    required this.id,
    required this.attendanceRecordId,
    required this.date,
    this.originalClockIn,
    this.originalClockOut,
    this.requestedClockIn,
    this.requestedClockOut,
    this.reason = '',
    this.status,
    this.managerComments,
    this.employeeName,
  });

  final String id;

  /// Set on my team's requests (`fullName` today, `name` per the contract).
  final String? employeeName;
  final String attendanceRecordId;
  final String date;
  final String? originalClockIn;
  final String? originalClockOut;
  final String? requestedClockIn;
  final String? requestedClockOut;
  final String reason;
  final String? status;
  final String? managerComments;

  bool get isPending => status == 'PENDING';

  factory Regularization.fromJson(Map<String, dynamic> json) => Regularization(
        id: '${json['id']}',
        attendanceRecordId: '${json['attendanceRecordId']}',
        date: (json['date'] as String?) ?? '',
        originalClockIn: json['originalClockIn'] as String?,
        originalClockOut: json['originalClockOut'] as String?,
        requestedClockIn: json['requestedClockIn'] as String?,
        requestedClockOut: json['requestedClockOut'] as String?,
        reason: (json['reason'] as String?) ?? '',
        status: json['status'] as String?,
        managerComments: json['managerComments'] as String?,
        employeeName: json['employee'] is Map
            ? ((json['employee'] as Map)['name'] ?? (json['employee'] as Map)['fullName']) as String?
            : null,
      );
}
