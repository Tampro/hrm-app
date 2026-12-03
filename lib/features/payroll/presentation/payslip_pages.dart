import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/payslip_models.dart';
import '../data/payslip_repository.dart';

String money(BuildContext context, double v) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag()).format(v);

/// Payslips are sensitive: block screenshots / recents thumbnails (Android)
/// while these pages are open.
mixin _SecureScreen<T extends StatefulWidget> on State<T> {
  static const _channel = MethodChannel('com.specom.hrm/secure');

  @override
  void initState() {
    super.initState();
    _channel.invokeMethod('setSecure', true).catchError((_) => null);
  }

  @override
  void dispose() {
    _channel.invokeMethod('setSecure', false).catchError((_) => null);
    super.dispose();
  }
}

/// My payslips (`/payroll/me/payslips`, APP-BE-04).
class PayslipListPage extends StatefulWidget {
  const PayslipListPage({super.key});

  @override
  State<PayslipListPage> createState() => _PayslipListPageState();
}

class _PayslipListPageState extends State<PayslipListPage> with _SecureScreen {
  final _repo = Get.find<PayslipRepository>();
  List<PayslipSummary>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final items = await _repo.mine();
      if (mounted) setState(() => _items = items);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.payslips), centerTitle: true, elevation: 0),
      body: _error != null
          ? TestId(
              TestIds.payslipsError,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)),
                  TextButton(onPressed: _load, child: Text(l.retry)),
                ]),
              ),
            )
          : items == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: items.isEmpty
                      ? ListView(children: [
                          TestId(TestIds.payslipsEmpty,
                              child: Padding(
                                  padding: const EdgeInsets.all(32),
                                  child: Center(child: Text(l.noPayslips)))),
                        ])
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            for (final p in items)
                              TestId(
                                TestIds.payslipItem(p.id),
                                child: Card(
                                  color: AppColors.primary,
                                  child: ListTile(
                                    leading: const Icon(Icons.receipt_long),
                                    title: Text(l.payPeriod('${p.periodMonth}', '${p.periodYear}'),
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text('${l.payDate}: ${p.payDate ?? '—'}'),
                                    trailing: Text(money(context, p.netPay),
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    onTap: () => Get.to(() => PayslipDetailPage(summary: p)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
    );
  }
}

class PayslipDetailPage extends StatefulWidget {
  const PayslipDetailPage({super.key, required this.summary});

  final PayslipSummary summary;

  @override
  State<PayslipDetailPage> createState() => _PayslipDetailPageState();
}

class _PayslipDetailPageState extends State<PayslipDetailPage> with _SecureScreen {
  final _repo = Get.find<PayslipRepository>();
  PayslipDetail? _detail;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final d = await _repo.detail(widget.summary.id);
      if (mounted) setState(() => _detail = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.summary;
    final d = _detail;
    Widget row(String label, String value, {bool bold = false, Color? color}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: Text(label)),
            Text(value,
                style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, color: color)),
          ]),
        );
    String n(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    return Scaffold(
      appBar: AppBar(title: Text(l.payPeriod('${s.periodMonth}', '${s.periodYear}')), elevation: 0),
      body: _error != null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)),
              TextButton(onPressed: _load, child: Text(l.retry)),
            ]))
          : d == null
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Text(l.netPay),
                        TestId(TestIds.payslipNetPay,
                            child: Text(money(context, d.netPay),
                                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold))),
                        Text('${d.periodStart ?? ''} → ${d.periodEnd ?? ''} · ${l.payDate}: ${d.payDate ?? '—'}',
                            style: const TextStyle(fontSize: 12)),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    row(l.basicSalary, money(context, d.basicSalary)),
                    row(l.workingDays, '${d.workingDays}'),
                    row(l.presentDays, n(d.presentDays)),
                    row(l.paidLeaveDays, n(d.paidLeaveDays)),
                    row(l.unpaidLeaveDays, n(d.unpaidLeaveDays)),
                    if (d.overtimeHours > 0)
                      row('${l.overtime} (${n(d.overtimeHours)}h)', money(context, d.overtimeAmount)),
                    const Divider(height: 24),
                    Text(l.earnings, style: const TextStyle(fontWeight: FontWeight.bold)),
                    for (final line in d.earnings) row(line.name, money(context, line.amount)),
                    row(l.grossPay, money(context, d.grossPay), bold: true),
                    const Divider(height: 24),
                    Text(l.deductions, style: const TextStyle(fontWeight: FontWeight.bold)),
                    for (final line in d.deductions)
                      row(line.name, '-${money(context, line.amount)}', color: Colors.redAccent),
                    if (d.lopDeduction > 0)
                      row(l.lopDeduction, '-${money(context, d.lopDeduction)}', color: Colors.redAccent),
                    if (d.unpaidLeaveDeduction > 0)
                      row(l.unpaidLeaveDeduction, '-${money(context, d.unpaidLeaveDeduction)}',
                          color: Colors.redAccent),
                    if (d.loanDeduction > 0)
                      row(l.loanDeduction, '-${money(context, d.loanDeduction)}', color: Colors.redAccent),
                    row(l.totalDeductions, '-${money(context, d.totalDeductions)}', bold: true),
                    const Divider(height: 24),
                    row(l.netPay, money(context, d.netPay), bold: true),
                  ],
                ),
    );
  }
}
