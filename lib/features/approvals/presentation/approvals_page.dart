import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../auth/session_controller.dart';
import '../../leave/data/leave_models.dart';
import '../../overtime/data/overtime_models.dart';
import '../../overtime/data/overtime_repository.dart';
import '../../overtime/presentation/overtime_page.dart' show hoursText;
import '../../attendance/data/attendance_models.dart';
import '../data/team_leave_repository.dart';
import '../data/team_regularization_repository.dart';

/// Managers see this when they hold a team approval permission (APP-BE-09/13).
bool canApproveTeam(SessionController s) => const ['LEAVE_APPROVE_TEAM', 'OVERTIME_APPROVE_TEAM', 'ATTENDANCE_APPROVE_TEAM']
    .any((p) => s.user.value?.can(p) ?? false);

/// Pending leave and overtime requests of my direct reports; approve or reject.
class ApprovalsPage extends StatefulWidget {
  const ApprovalsPage({super.key});

  @override
  State<ApprovalsPage> createState() => _ApprovalsPageState();
}

class _ApprovalsPageState extends State<ApprovalsPage> {
  final _leave = Get.find<TeamLeaveRepository>();
  final _overtime = Get.find<OvertimeRepository>();
  final _corrections = Get.find<TeamRegularizationRepository>();
  final _session = Get.find<SessionController>();
  List<LeaveApplication>? _leaves;
  List<OvertimeRequest>? _ots;
  List<Regularization>? _regs;
  String? _regError;
  String? _leaveError;
  String? _otError;

  bool get _canLeave => _session.user.value?.can('LEAVE_APPROVE_TEAM') ?? false;
  bool get _canOt => _session.user.value?.can('OVERTIME_APPROVE_TEAM') ?? false;
  bool get _canReg => _session.user.value?.can('ATTENDANCE_APPROVE_TEAM') ?? false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _leaveError = null;
      _otError = null;
      _regError = null;
    });
    await Future.wait([
      if (_canLeave)
        _leave.pending().then((v) => _leaves = v).catchError((Object e) {
          _leaveError = e is ApiException ? e.message : '$e';
          return const <LeaveApplication>[];
        }),
      if (_canOt)
        _overtime.team().then((v) => _ots = v).catchError((Object e) {
          _otError = e is ApiException ? e.message : '$e';
          return const <OvertimeRequest>[];
        }),
      if (_canReg)
        _corrections.pending().then((v) => _regs = v).catchError((Object e) {
          _regError = e is ApiException ? e.message : '$e';
          return const <Regularization>[];
        }),
    ]);
    if (mounted) setState(() {});
  }

  /// Asks for optional comments, then sends the decision.
  Future<void> _decide({
    required bool approve,
    required Future<void> Function({String? comments}) send,
    required AppLocalizations l,
  }) async {
    final field = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approve ? l.approve : l.reject),
        content: TestId(
          TestIds.decisionComments,
          child: TextField(controller: field, maxLines: 3, decoration: InputDecoration(labelText: l.commentsOptional)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          TestId(
            TestIds.decisionConfirm,
            child: FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(approve ? l.approve : l.reject),
            ),
          ),
        ],
      ),
    );
    final comments = field.text.trim();
    field.dispose();
    if (ok != true) return;
    try {
      await send(comments: comments.isEmpty ? null : comments);
      showError(approve ? l.approvedDone : l.rejectedDone);
    } on ApiException catch (e) {
      showError(e.message);
    }
    await _load();
  }

  Widget _actions(String id, AppLocalizations l,
          {required Future<void> Function({String? comments}) onApprove,
          required Future<void> Function({String? comments}) onReject}) =>
      Row(mainAxisAlignment: MainAxisAlignment.end, children: [
        TestId(
          TestIds.rejectButton(id),
          child: TextButton(
            onPressed: () => _decide(approve: false, send: onReject, l: l),
            child: Text(l.reject, style: const TextStyle(color: Colors.redAccent)),
          ),
        ),
        const SizedBox(width: 8),
        TestId(
          TestIds.approveButton(id),
          child: FilledButton(
            onPressed: () => _decide(approve: true, send: onApprove, l: l),
            child: Text(l.approve),
          ),
        ),
      ]);

  static String _time(String? t) => shortTime(t) ?? '--:--';

  Widget _list<T>(List<T>? items, String? error, AppLocalizations l, Widget Function(T) card) {
    if (error != null) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error, textAlign: TextAlign.center)));
    }
    if (items == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _load,
      child: items.isEmpty
          ? ListView(children: [
              Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l.noPendingApprovals))),
            ])
          : ListView(padding: const EdgeInsets.all(16), children: [for (final i in items) card(i)]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final tabs = <(Widget, Widget)>[
      if (_canLeave)
        (
          TestId(TestIds.approvalsLeaveTab, child: Tab(text: '${l.navLeave} (${_leaves?.length ?? '…'})')),
          _list<LeaveApplication>(_leaves, _leaveError, l, (a) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(a.employeeName ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${a.leaveType.name} · ${a.startDate} → ${a.endDate} · ${a.days}d'),
                    Text(a.reason, style: const TextStyle(color: Colors.grey)),
                    _actions(a.id, l,
                        onApprove: ({comments}) => _leave.approve(a.id, comments: comments),
                        onReject: ({comments}) => _leave.reject(a.id, comments: comments)),
                  ]),
                ),
              )),
        ),
      if (_canOt)
        (
          TestId(TestIds.approvalsOvertimeTab, child: Tab(text: '${l.overtime} (${_ots?.length ?? '…'})')),
          _list<OvertimeRequest>(_ots, _otError, l, (r) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.employeeName ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${r.workDate} · ${r.rate?.name ?? ''} · ${l.hoursShort(hoursText(r.actualHours ?? r.plannedHours))}'),
                    Text(r.reason, style: const TextStyle(color: Colors.grey)),
                    _actions(r.id, l,
                        onApprove: ({comments}) => _overtime.approve(r.id, comments: comments),
                        onReject: ({comments}) => _overtime.reject(r.id, comments: comments)),
                  ]),
                ),
              )),
        ),
      if (_canReg)
        (
          TestId(TestIds.approvalsCorrectionsTab, child: Tab(text: '${l.regularize} (${_regs?.length ?? '…'})')),
          _list<Regularization>(_regs, _regError, l, (r) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(r.employeeName ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('${r.date} · ${_time(r.originalClockIn)} → ${_time(r.originalClockOut)}'
                        '  ⇒  ${_time(r.requestedClockIn ?? r.originalClockIn)} → ${_time(r.requestedClockOut ?? r.originalClockOut)}'),
                    Text(r.reason, style: const TextStyle(color: Colors.grey)),
                    _actions(r.id, l,
                        onApprove: ({comments}) => _corrections.approve(r.id, comments: comments),
                        onReject: ({comments}) => _corrections.reject(r.id, comments: comments)),
                  ]),
                ),
              )),
        ),
    ];
    if (tabs.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(l.approvals)), body: Center(child: Text(l.noPendingApprovals)));
    }
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.approvals, style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          bottom: TabBar(labelColor: AppColors.accent, tabs: [for (final t in tabs) t.$1]),
        ),
        body: TabBarView(children: [for (final t in tabs) t.$2]),
      ),
    );
  }
}
