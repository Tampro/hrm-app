import 'package:get/get.dart';

import '../../core/network/api_exception.dart';
import 'data/attendance_models.dart';
import 'data/attendance_repository.dart';

/// Report tab: my month of attendance (APP-BE-03) and my regularization
/// requests (APP-BE-02).
class ReportController extends GetxController {
  ReportController(this._attendance, {DateTime Function()? clock})
      : _now = clock ?? DateTime.now;

  final AttendanceRepository _attendance;
  final DateTime Function() _now;

  late final month = Rx<DateTime>(DateTime(_now().year, _now().month));
  final data = Rxn<MyMonth>();
  final requests = <Regularization>[].obs;
  final loading = false.obs;
  final error = RxnString();

  String get monthParam =>
      '${month.value.year}-${month.value.month.toString().padLeft(2, '0')}';

  bool get canGoNext {
    final now = _now();
    return month.value.isBefore(DateTime(now.year, now.month));
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> previousMonth() => _setMonth(DateTime(month.value.year, month.value.month - 1));

  Future<void> nextMonth() async {
    if (canGoNext) await _setMonth(DateTime(month.value.year, month.value.month + 1));
  }

  Future<void> _setMonth(DateTime value) {
    month.value = value;
    return load();
  }

  Future<void> load() async {
    loading.value = true;
    error.value = null;
    try {
      final results = await Future.wait([
        _attendance.myMonth(month: monthParam),
        _attendance.myRegularizations(),
      ]);
      data.value = await _withTodayLocations(results[0] as MyMonth);
      requests.assignAll(results[1] as List<Regularization>);
    } on ApiException catch (e) {
      data.value = null;
      error.value = e.message;
    } finally {
      loading.value = false;
    }
  }

  /// The month list has no clock-in/out location yet (APP-BE-22); `/me/today`
  /// has it for today, so fill that one day. Best effort: a failure keeps the
  /// month as it is.
  Future<MyMonth> _withTodayLocations(MyMonth m) async {
    final now = _now();
    if (m.year != now.year || m.month != now.month) return m;
    try {
      final record = (await _attendance.today()).record;
      if (record == null) return m;
      return MyMonth(
          year: m.year,
          month: m.month,
          summary: m.summary,
          days: [for (final d in m.days) d.withLocationsOf(record)]);
    } on ApiException {
      return m;
    }
  }

  /// Throws [ApiException] so the form can show the message and stay open.
  Future<void> requestRegularization({
    required MyDay day,
    String? clockIn,
    String? clockOut,
    required String reason,
  }) async {
    await _attendance.requestRegularization(
      attendanceRecordId: day.recordId!,
      requestedClockIn: clockIn,
      requestedClockOut: clockOut,
      reason: reason,
    );
    await load();
  }

  Future<void> cancelRequest(Regularization request) async {
    await _attendance.deleteRegularization(request.id);
    await load();
  }
}
