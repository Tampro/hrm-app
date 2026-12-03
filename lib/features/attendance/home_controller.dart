import 'package:get/get.dart';

import '../../core/device/location_service.dart';
import '../../core/network/api_exception.dart';
import '../leave/data/leave_models.dart';
import '../leave/data/leave_repository.dart';
import '../holidays/data/holiday.dart';
import '../holidays/data/holiday_repository.dart';
import '../leave/presentation/leave_apply_page.dart' show formatDate;
import '../notifications/data/notification_repository.dart';
import 'data/attendance_models.dart';
import 'data/attendance_repository.dart';

/// Home tab: today's attendance (clock in/out) and my leave balances.
/// Created by the Home page and deleted with it (no data kept across users).
class HomeController extends GetxController {
  HomeController(this._attendance, this._leave, [this._notifications, this._holidays, this._location]);

  final AttendanceRepository _attendance;
  final LeaveRepository _leave;
  final NotificationRepository? _notifications;
  final HolidayRepository? _holidays;
  final LocationService? _location;

  /// True while a break start/end is being sent.
  final breaking = false.obs;

  /// The next holiday within 12 months (secondary: null on error).
  final nextHoliday = Rxn<Holiday>();

  /// Unread NotificationsPage (bell badge); 0 when the count cannot be read.
  final unread = 0.obs;

  final today = Rxn<TodayAttendance>();
  final leave = Rxn<MyLeave>();
  final loading = false.obs;
  final clocking = false.obs;

  /// Error of the last load (shown with a retry); action errors use [showMessage].
  final error = RxnString();

  /// Set by the page to show a SnackBar.
  void Function(String message)? showMessage;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final results = await Future.wait([_attendance.today(), _leave.me()]);
      today.value = results[0] as TodayAttendance;
      leave.value = results[1] as MyLeave;
      refreshUnread();
      _loadNextHoliday();
    } on ApiException catch (e) {
      error.value = e.message;
    } finally {
      loading.value = false;
    }
  }

  Future<void> _loadNextHoliday() async {
    final repo = _holidays;
    if (repo == null) return;
    final now = DateTime.now();
    final today = formatDate(now);
    try {
      final list = await repo.mine(from: today, to: formatDate(now.add(const Duration(days: 365))));
      final upcoming = upcomingHolidays(list, today);
      nextHoliday.value = upcoming.isEmpty ? null : upcoming.first;
    } on ApiException {
      nextHoliday.value = null;
    }
  }

  /// The badge is secondary: a failure keeps the last value.
  Future<void> refreshUnread() async {
    final repo = _notifications;
    if (repo == null) return;
    try {
      unread.value = await repo.unreadCount();
    } on ApiException {
      // keep the last value
    }
  }

  /// Returns true when the server accepted the punch.
  /// The position is attached when available (GPS); otherwise MANUAL.
  Future<bool> clockIn() => _clock((loc) => _attendance.clockIn(location: loc));

  Future<bool> clockOut() => _clock((loc) => _attendance.clockOut(location: loc));

  Future<bool> _clock(Future<AttendanceRecord> Function(ClockLocation?) call) async {
    if (clocking.value) return false;
    clocking.value = true;
    try {
      final location = await _location?.current();
      await call(location);
      // Re-read: canClockIn/canClockOut and the record come from the server.
      today.value = await _attendance.today();
      return true;
    } on ApiException catch (e) {
      showMessage?.call(e.message);
      return false;
    } finally {
      clocking.value = false;
    }
  }

  /// Start or end the break depending on the current record (APP-BE-07).
  Future<bool> toggleBreak() async {
    final record = today.value?.record;
    if (breaking.value || record == null || !record.isOpen) return false;
    breaking.value = true;
    try {
      record.onBreak ? await _attendance.breakEnd() : await _attendance.breakStart();
      today.value = await _attendance.today();
      return true;
    } on ApiException catch (e) {
      showMessage?.call(e.message);
      return false;
    } finally {
      breaking.value = false;
    }
  }
}
