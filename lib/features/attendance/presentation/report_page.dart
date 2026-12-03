import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/attendance/data/attendance_models.dart';
import 'package:attendance/features/attendance/data/attendance_repository.dart';
import 'package:attendance/features/attendance/report_controller.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

String recordStatusLabel(AppLocalizations l, String? status) => switch (status) {
      'PRESENT' => l.recordPresent,
      'ABSENT' => l.recordAbsent,
      'HALF_DAY' => l.recordHalfDay,
      'ON_LEAVE' => l.recordOnLeave,
      'HOLIDAY' => l.recordHoliday,
      _ => status ?? '',
    };

String requestStatusLabel(AppLocalizations l, String? status) => switch (status) {
      'PENDING' => l.statusPending,
      'APPROVED' => l.statusApproved,
      'REJECTED' => l.statusRejected,
      _ => status ?? '',
    };

/// Report tab: my attendance of a month + correction (regularization) requests.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  late final ReportController c;

  @override
  void initState() {
    super.initState();
    c = Get.put(ReportController(Get.find<AttendanceRepository>()));
  }

  @override
  void dispose() {
    Get.delete<ReportController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.attendanceReport, style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: c.load,
        child: Obx(() {
          final month = c.month.value;
          final data = c.data.value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(children: [
                TestId(TestIds.reportPrevMonth,
                    child: IconButton(
                        tooltip: l.previousMonth,
                        onPressed: c.loading.value ? null : c.previousMonth,
                        icon: const Icon(Icons.chevron_left))),
                Expanded(
                  child: TestId(TestIds.reportMonthTitle,
                      child: Text(l.monthTitle('${month.month}', '${month.year}'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                ),
                TestId(TestIds.reportNextMonth,
                    child: IconButton(
                        tooltip: l.nextMonth,
                        onPressed: c.loading.value || !c.canGoNext ? null : c.nextMonth,
                        icon: const Icon(Icons.chevron_right))),
              ]),
              if (c.loading.value && data == null)
                const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator())),
              if (c.error.value != null)
                TestId(TestIds.reportError,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(children: [
                        Text(c.error.value!, textAlign: TextAlign.center),
                        TextButton(onPressed: c.load, child: Text(l.retry)),
                      ]),
                    )),
              if (data != null) ...[
                _Summary(summary: data.summary, l: l),
                const SizedBox(height: 12),
                if (data.days.isEmpty)
                  Padding(padding: const EdgeInsets.all(24), child: Text(l.noRecords)),
                for (final day in data.days) _DayTile(day: day, l: l, onRegularize: _openForm),
                if (c.requests.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(l.myRequests,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  for (final r in c.requests) _RequestTile(request: r, l: l, onCancel: _cancel),
                ],
              ],
            ],
          );
        }),
      ),
    );
  }

  Future<void> _cancel(Regularization request) async {
    try {
      await c.cancelRequest(request);
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  Future<void> _openForm(MyDay day) async {
    final sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _RegularizeForm(day: day, controller: c),
    );
    if (sent == true && mounted) showError(AppLocalizations.of(context).regularizationSent);
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.l});

  final MyMonthSummary summary;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    Widget cell(String label, String value) => Expanded(
          child: Column(children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text(label, style: const TextStyle(fontSize: 12)),
          ]),
        );
    return TestId(
      TestIds.reportSummary,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          cell(l.summaryPresent, '${summary.presentDays}'),
          cell(l.summaryLate, '${summary.lateCount}'),
          cell(l.summaryAbsent, '${summary.absentDays}'),
          cell(l.summaryLeave, '${summary.leaveDays}'),
          cell(l.summaryHours, summary.totalHours.toStringAsFixed(1)),
        ]),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({required this.day, required this.l, required this.onRegularize});

  final MyDay day;
  final AppLocalizations l;
  final void Function(MyDay) onRegularize;

  @override
  Widget build(BuildContext context) {
    final flags = [
      if (day.late) l.late,
      if (day.earlyDeparture) l.earlyDeparture,
    ].join(' · ');
    return TestId(
      TestIds.reportDay(day.date),
      child: Card(
        child: ListTile(
          title: Text('${day.date} · ${recordStatusLabel(l, day.status)}'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${shortTime(day.clockIn) ?? '--:--'} → ${shortTime(day.clockOut) ?? '--:--'}'
                  '${flags.isEmpty ? '' : '  ($flags)'}'),
              if (day.hasLocation)
                TestId(TestIds.reportLocation(day.date), child: _DayLocations(day: day, l: l)),
            ],
          ),
          trailing: day.hasRegularization
              ? Text(l.regularizationSentBadge, style: const TextStyle(fontSize: 12))
              : day.canRegularize
                  ? TestId(TestIds.reportRegularize(day.date),
                      child: TextButton(onPressed: () => onRegularize(day), child: Text(l.regularize)))
                  : null,
        ),
      ),
    );
  }
}

/// "In: GPS ±12 m · Out: No location"; a GPS point opens in the maps app.
class _DayLocations extends StatelessWidget {
  const _DayLocations({required this.day, required this.l});

  final MyDay day;
  final AppLocalizations l;

  String _method(RecordedLocation loc) => switch (loc.method) {
        'GPS' => loc.accuracyM == null
            ? l.clockMethodGpsNoAccuracy
            : l.clockMethodGps(loc.accuracyM!.round().toString()),
        'QR' => l.clockMethodQr,
        _ => l.clockMethodManual,
      };

  Widget _item(String Function(String) label, RecordedLocation? loc) {
    if (loc == null) return const SizedBox.shrink();
    final text = Text(label(_method(loc)), style: const TextStyle(fontSize: 12));
    final uri = loc.mapUri;
    if (uri == null) return text;
    return Tooltip(
      message: l.openMap,
      child: InkWell(
        onTap: () async {
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            showError(l.cannotOpenMap);
          }
        },
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.place_outlined, size: 14, color: AppColors.brand),
          const SizedBox(width: 2),
          DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.brand, decoration: TextDecoration.underline),
              child: text),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(spacing: 12, runSpacing: 2, children: [
          _item(l.clockInAt, day.clockInLocation),
          _item(l.clockOutAt, day.clockOutLocation),
        ]),
      );
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request, required this.l, required this.onCancel});

  final Regularization request;
  final AppLocalizations l;
  final void Function(Regularization) onCancel;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          title: Text('${request.date} · ${requestStatusLabel(l, request.status)}'),
          subtitle: Text(
              '${shortTime(request.requestedClockIn ?? request.originalClockIn) ?? '--:--'} → '
              '${shortTime(request.requestedClockOut ?? request.originalClockOut) ?? '--:--'}\n'
              '${request.reason}'
              '${request.managerComments == null ? '' : '\n${request.managerComments}'}'),
          isThreeLine: true,
          trailing: request.isPending
              ? TestId(
                  TestIds.regularizationCancel(request.date),
                  child: IconButton(
                      tooltip: l.cancelRequest,
                      onPressed: () => onCancel(request),
                      icon: const Icon(Icons.delete_outline)),
                )
              : null,
        ),
      );
}

final _timePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

class _RegularizeForm extends StatefulWidget {
  const _RegularizeForm({required this.day, required this.controller});

  final MyDay day;
  final ReportController controller;

  @override
  State<_RegularizeForm> createState() => _RegularizeFormState();
}

class _RegularizeFormState extends State<_RegularizeForm> {
  final _form = GlobalKey<FormState>();
  late final _in = TextEditingController(text: shortTime(widget.day.clockIn) ?? '');
  late final _out = TextEditingController(text: shortTime(widget.day.clockOut) ?? '');
  final _reason = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _in.dispose();
    _out.dispose();
    _reason.dispose();
    super.dispose();
  }

  /// Empty or the same as the record = not requested.
  String? _changed(TextEditingController field, String? original) {
    final v = field.text.trim();
    return v.isEmpty || v == shortTime(original) ? null : v;
  }

  Future<void> _submit(AppLocalizations l) async {
    if (!_form.currentState!.validate()) return;
    final clockIn = _changed(_in, widget.day.clockIn);
    final clockOut = _changed(_out, widget.day.clockOut);
    if (clockIn == null && clockOut == null) {
      setState(() => _error = l.atLeastOneTime);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.controller.requestRegularization(
        day: widget.day,
        clockIn: clockIn,
        clockOut: clockOut,
        reason: _reason.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    String? time(String? v) =>
        (v == null || v.trim().isEmpty || _timePattern.hasMatch(v.trim())) ? null : l.invalidTime;
    return Padding(
      padding: EdgeInsets.only(
          left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.regularizeTitle(widget.day.date),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(l.keepUnchanged, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: TestId(TestIds.regularizeClockIn,
                    child: TextFormField(
                      controller: _in,
                      keyboardType: TextInputType.datetime,
                      decoration: appInputDecoration(l.requestedClockIn),
                      validator: time,
                    )),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TestId(TestIds.regularizeClockOut,
                    child: TextFormField(
                      controller: _out,
                      keyboardType: TextInputType.datetime,
                      decoration: appInputDecoration(l.requestedClockOut),
                      validator: time,
                    )),
              ),
            ]),
            const SizedBox(height: 12),
            TestId(TestIds.regularizeReason,
                child: TextFormField(
                  controller: _reason,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: appInputDecoration(l.reason),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                )),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ),
            PrimaryButton(
                label: l.submit,
                loading: _sending,
                onPressed: () => _submit(l),
                testId: TestIds.regularizeSubmit),
          ],
        ),
      ),
    );
  }
}
