import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/features/leave/data/leave_models.dart';
import 'package:attendance/features/leave/data/leave_repository.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:attendance/view/Navigationbar/report/report.dart' show requestStatusLabel;
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Activity tab: my latest leave requests (the 5 of `/attendance/me/leave`),
/// split into upcoming and past. Team leave waits for APP-BE-09.
class activity extends StatefulWidget {
  const activity({super.key});

  @override
  State<activity> createState() => _activityState();
}

class _activityState extends State<activity> {
  MyLeave? _leave;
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
      final leave = await Get.find<LeaveRepository>().me();
      if (mounted) setState(() => _leave = leave);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final apps = _leave?.recentApplications ?? const <LeaveApplicationSummary>[];
    final upcoming = apps.where((a) => a.endDate.compareTo(today) >= 0).toList();
    final past = apps.where((a) => a.endDate.compareTo(today) < 0).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.activity, style: const TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          elevation: 0,
          bottom: TabBar(
            labelColor: Colors.black,
            tabs: [Tab(text: l.upcoming), Tab(text: l.past)],
          ),
        ),
        body: _loading && _leave == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(onPressed: _load, child: Text(l.retry)),
                  ]))
                : TabBarView(children: [
                    _list(context, l, upcoming),
                    _list(context, l, past),
                  ]),
      ),
    );
  }

  Widget _list(BuildContext context, AppLocalizations l, List<LeaveApplicationSummary> items) =>
      RefreshIndicator(
        onRefresh: _load,
        child: items.isEmpty
            ? ListView(children: [
                Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(child: Text(l.noApplications))),
              ])
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final a in items)
                    TestId(
                      TestIds.activityLeave(a.id),
                      child: Card(
                        color: AppColors.primary,
                        child: ListTile(
                          leading: CircleAvatar(backgroundColor: a.leaveType.colorValue),
                          title: Text(a.leaveType.name,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${a.startDate} → ${a.endDate} · ${a.totalDays}d'),
                          trailing: Text(requestStatusLabel(l, a.status)),
                        ),
                      ),
                    ),
                ],
              ),
      );
}
