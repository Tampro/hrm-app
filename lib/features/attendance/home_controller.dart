import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import '../leave/data/leave_models.dart';
import '../leave/data/leave_repository.dart';
import '../notifications/data/notification_repository.dart';
import 'data/attendance_models.dart';
import 'data/attendance_repository.dart';

/// Home tab: today's attendance (clock in/out) and my leave balances.
/// Created by the Home page and deleted with it (no data kept across users).
class HomeController extends GetxController {
  HomeController(this._attendance, this._leave, [this._notifications]);

  final AttendanceRepository _attendance;
  final LeaveRepository _leave;
  final NotificationRepository? _notifications;

  /// Unread notifications (bell badge); 0 when the count cannot be read.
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
    } on ApiException catch (e) {
      error.value = e.message;
    } finally {
      loading.value = false;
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
  Future<bool> clockIn() => _clock(() => _attendance.clockIn());

  Future<bool> clockOut() => _clock(() => _attendance.clockOut());

  Future<bool> _clock(Future<AttendanceRecord> Function() call) async {
    if (clocking.value) return false;
    clocking.value = true;
    try {
      await call();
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
}
