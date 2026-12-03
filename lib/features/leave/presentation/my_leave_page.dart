import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:attendance/features/leave/presentation/leave_apply_page.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/features/attendance/presentation/report_page.dart' show requestStatusLabel;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// Activity tab: my leave requests (`/attendance/me/leave/applications`),
/// upcoming and past; a pending one can be cancelled. Team leave waits for
/// APP-BE-09.
class MyLeavePage extends StatefulWidget {
  const MyLeavePage({super.key});

  @override
  State<MyLeavePage> createState() => _MyLeavePageState();
}

class _MyLeavePageState extends State<MyLeavePage> {
  final _repo = Get.find<LeaveRepository>();
  List<LeaveApplication>? _items;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _repo.applications();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _cancel(LeaveApplication a, AppLocalizations l) async {
    try {
      await _repo.cancel(a.id);
      showError(l.leaveCancelled);
      await _load();
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = formatDate(DateTime.now());
    final items = _items ?? const <LeaveApplication>[];
    final upcoming = items.where((a) => a.endDate.compareTo(today) >= 0).toList();
    final past = items.where((a) => a.endDate.compareTo(today) < 0).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.myLeaveRequests, style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
          bottom: TabBar(labelColor: Colors.black, tabs: [Tab(text: l.upcoming), Tab(text: l.past)]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'activity_apply',
          onPressed: () async {
            if (await Get.to<bool>(() => const LeaveApplyPage()) == true) _load();
          },
          backgroundColor: const Color.fromARGB(255, 146, 122, 149),
          label: Text(l.applyLeave,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        ),
        body: _loading && _items == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)),
                    TextButton(onPressed: _load, child: Text(l.retry)),
                  ]))
                : TabBarView(children: [_list(l, upcoming), _list(l, past)]),
      ),
    );
  }

  Widget _list(AppLocalizations l, List<LeaveApplication> items) => RefreshIndicator(
        onRefresh: _load,
        child: items.isEmpty
            ? ListView(children: [
                Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l.noApplications))),
              ])
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  for (final a in items)
                    TestId(
                      TestIds.activityLeave(a.id),
                      child: Card(
                        color: AppColors.primary,
                        child: ListTile(
                          leading: CircleAvatar(backgroundColor: a.leaveType.colorValue),
                          title: Text('${a.leaveType.name} · ${requestStatusLabel(l, a.status)}',
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${a.startDate} → ${a.endDate} · ${a.days}d\n${a.reason}'
                              '${a.managerComments == null ? '' : '\n${a.managerComments}'}'),
                          isThreeLine: true,
                          trailing: a.isPending
                              ? Row(mainAxisSize: MainAxisSize.min, children: [
                                  TestId(
                                    TestIds.leaveEdit(a.id),
                                    child: IconButton(
                                      tooltip: l.editLeave,
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () async {
                                        if (await Get.to<bool>(() => LeaveApplyPage(existing: a)) == true) _load();
                                      },
                                    ),
                                  ),
                                  TestId(
                                    TestIds.leaveCancel(a.id),
                                    child: IconButton(
                                      tooltip: l.cancelLeave,
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _cancel(a, l),
                                    ),
                                  ),
                                ])
                              : null,
                        ),
                      ),
                    ),
                ],
              ),
      );
}
