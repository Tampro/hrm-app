import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../attendance/presentation/report_page.dart' show requestStatusLabel;
import '../../leave/presentation/leave_apply_page.dart' show formatDate, parseDate;
import '../data/overtime_models.dart';
import '../data/overtime_repository.dart';

String hoursText(double h) => h == h.roundToDouble() ? h.toInt().toString() : h.toString();

/// `2,5` or `2.5` → 2.5
double? parseHours(String? v) => double.tryParse((v ?? '').trim().replaceAll(',', '.'));

/// My overtime requests (APP-BE-13): register, confirm actual hours, cancel.
class OvertimePage extends StatefulWidget {
  const OvertimePage({super.key});

  @override
  State<OvertimePage> createState() => _OvertimePageState();
}

class _OvertimePageState extends State<OvertimePage> {
  final _repo = Get.find<OvertimeRepository>();
  List<OvertimeRequest>? _items;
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

  Future<void> _cancel(OvertimeRequest r, AppLocalizations l) async {
    try {
      await _repo.cancel(r.id);
      showError(l.overtimeCancelled);
      await _load();
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  Future<void> _confirmHours(OvertimeRequest r, AppLocalizations l) async {
    final field = TextEditingController(text: hoursText(r.actualHours ?? r.plannedHours));
    final hours = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.confirmActualHours),
        content: TextField(
          controller: field,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l.actualHours, helperText: l.hoursRange),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(
            onPressed: () {
              final h = parseHours(field.text);
              if (validOvertimeHours(h)) Navigator.pop(ctx, h);
            },
            child: Text(l.save),
          ),
        ],
      ),
    );
    field.dispose();
    if (hours == null) return;
    try {
      await _repo.confirmActualHours(r.id, hours);
      await _load();
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.myOvertime), centerTitle: true, elevation: 0),
      floatingActionButton: TestId(
        TestIds.overtimeRegister,
        child: FloatingActionButton.extended(
          onPressed: () async {
            if (await Get.to<bool>(() => const OvertimeRegisterPage()) == true) _load();
          },
          icon: const Icon(Icons.add),
          label: Text(l.registerOvertime),
        ),
      ),
      body: _error != null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.all(24), child: Text(_error!, textAlign: TextAlign.center)),
              TextButton(onPressed: _load, child: Text(l.retry)),
            ]))
          : items == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: items.isEmpty
                      ? ListView(children: [
                          Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l.noOvertime))),
                        ])
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                          children: [
                            for (final r in items)
                              TestId(
                                TestIds.overtimeItem(r.id),
                                child: Card(
                                  child: ListTile(
                                    title: Text('${r.workDate} · ${r.rate?.name ?? ''}',
                                        style: const TextStyle(fontWeight: FontWeight.bold)),
                                    subtitle: Text([
                                      '${l.plannedHours}: ${l.hoursShort(hoursText(r.plannedHours))}',
                                      if (r.actualHours != null)
                                        '${l.actualHours}: ${l.hoursShort(hoursText(r.actualHours!))}',
                                      requestStatusLabel(l, r.status),
                                      r.reason,
                                      if (r.managerComments != null) r.managerComments!,
                                    ].join('\n')),
                                    isThreeLine: true,
                                    trailing: r.isPending
                                        ? Row(mainAxisSize: MainAxisSize.min, children: [
                                            IconButton(
                                              tooltip: l.confirmActualHours,
                                              icon: const Icon(Icons.timer_outlined),
                                              onPressed: () => _confirmHours(r, l),
                                            ),
                                            TestId(
                                              TestIds.overtimeCancel(r.id),
                                              child: IconButton(
                                                tooltip: l.cancelRequest,
                                                icon: const Icon(Icons.delete_outline),
                                                onPressed: () => _cancel(r, l),
                                              ),
                                            ),
                                          ])
                                        : null,
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
    );
  }
}

/// Register overtime: rate, work date, planned hours, reason.
class OvertimeRegisterPage extends StatefulWidget {
  const OvertimeRegisterPage({super.key});

  @override
  State<OvertimeRegisterPage> createState() => _OvertimeRegisterPageState();
}

class _OvertimeRegisterPageState extends State<OvertimeRegisterPage> {
  final _repo = Get.find<OvertimeRepository>();
  final _form = GlobalKey<FormState>();
  final _date = TextEditingController(text: formatDate(DateTime.now()));
  final _hours = TextEditingController();
  final _reason = TextEditingController();
  List<OvertimeRate>? _rates;
  OvertimeRate? _rate;
  String? _loadError;
  String? _error;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  @override
  void dispose() {
    _date.dispose();
    _hours.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _loadRates() async {
    setState(() => _loadError = null);
    try {
      final rates = await _repo.rates();
      setState(() {
        _rates = rates;
        _rate = rates.isEmpty ? null : rates.first;
      });
    } on ApiException catch (e) {
      setState(() => _loadError = e.message);
    }
  }

  Future<void> _submit(AppLocalizations l) async {
    if (!_form.currentState!.validate() || _rate == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _repo.register(
        rateId: _rate!.id,
        workDate: _date.text.trim(),
        plannedHours: parseHours(_hours.text)!,
        reason: _reason.text.trim(),
      );
      showError(l.overtimeSent);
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
    final rates = _rates;
    return Scaffold(
      appBar: AppBar(title: Text(l.registerOvertime), centerTitle: true, elevation: 0),
      body: SafeArea(
        child: _loadError != null
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(padding: const EdgeInsets.all(24), child: Text(_loadError!, textAlign: TextAlign.center)),
                TextButton(onPressed: _loadRates, child: Text(l.retry)),
              ]))
            : rates == null
                ? const Center(child: CircularProgressIndicator())
                : rates.isEmpty
                    ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.noOvertimeRates)))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TestId(
                                TestIds.overtimeRate,
                                child: DropdownButtonFormField<OvertimeRate>(
                                  initialValue: _rate,
                                  isExpanded: true,
                                  decoration: appInputDecoration(l.overtimeRate),
                                  items: [
                                    for (final r in rates)
                                      DropdownMenuItem(value: r, child: Text('${r.name} (${hoursText(r.percent)}%)')),
                                  ],
                                  onChanged: (r) => setState(() => _rate = r),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TestId(
                                TestIds.overtimeDate,
                                child: TextFormField(
                                  controller: _date,
                                  keyboardType: TextInputType.datetime,
                                  decoration: appInputDecoration(l.workDate),
                                  validator: (v) => parseDate(v) == null ? l.invalidDate : null,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TestId(
                                TestIds.overtimeHours,
                                child: TextFormField(
                                  controller: _hours,
                                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                  decoration: appInputDecoration(l.plannedHours),
                                  validator: (v) => validOvertimeHours(parseHours(v)) ? null : l.hoursRange,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TestId(
                                TestIds.overtimeReason,
                                child: TextFormField(
                                  controller: _reason,
                                  maxLines: 3,
                                  decoration: appInputDecoration(l.reason),
                                  validator: (v) => (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (_error != null)
                                TestId(
                                  TestIds.overtimeError,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                                  ),
                                ),
                              PrimaryButton(
                                  label: l.submit,
                                  loading: _sending,
                                  onPressed: () => _submit(l),
                                  testId: TestIds.overtimeSubmit),
                            ],
                          ),
                        ),
                      ),
      ),
    );
  }
}
