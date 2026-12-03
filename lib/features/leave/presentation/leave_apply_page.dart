import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/leave_models.dart';
import '../../media/data/media_repository.dart';
import '../data/leave_repository.dart';

final _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

DateTime? parseDate(String? v) {
  final s = v?.trim() ?? '';
  if (!_datePattern.hasMatch(s)) return null;
  final d = DateTime.tryParse(s);
  // Reject rollovers like 2026-02-31.
  return d != null && formatDate(d) == s ? d : null;
}

String formatDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Apply for leave (`POST /attendance/me/leave/applications`, APP-BE-01), or
/// edit one of my pending requests when [existing] is given (`PUT …/{id}`,
/// full replacement). Pops `true` when the request was accepted.
class LeaveApplyPage extends StatefulWidget {
  const LeaveApplyPage({super.key, this.existing});

  final LeaveApplication? existing;

  @override
  State<LeaveApplyPage> createState() => _LeaveApplyPageState();
}

class _LeaveApplyPageState extends State<LeaveApplyPage> {
  final _repo = Get.find<LeaveRepository>();
  final _form = GlobalKey<FormState>();
  final _start = TextEditingController();
  final _end = TextEditingController();
  final _reason = TextEditingController();

  List<MyLeaveType>? _types;
  MyLeaveType? _type;
  String? _loadError;
  String? _error;
  bool _sending = false;

  /// Uploaded attachment (APP-BE-14); its id goes with the request.
  MediaFile? _attachment;
  bool _uploading = false;

  /// Checks type and size locally (JPEG/PNG/PDF, ≤ 5 MB), then uploads.
  Future<void> _pickAttachment(AppLocalizations l) async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: MediaRepository.allowedExtensions,
    );
    if (files.isEmpty) return;
    final file = files.first;
    final ext = (file.extension ?? '').replaceFirst('.', '').toLowerCase();
    if (!MediaRepository.allowedExtensions.contains(ext)) {
      showError(l.fileTypeNotAllowed);
      return;
    }
    if ((await file.length() ?? 0) > MediaRepository.maxBytes) {
      showError(l.fileTooLarge);
      return;
    }
    setState(() => _uploading = true);
    try {
      final uploaded = await Get.find<MediaRepository>().upload(await file.readAsBytes(), file.name);
      if (mounted) setState(() => _attachment = uploaded);
    } on ApiException catch (e) {
      showError(e.message);
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _start.text = e.startDate;
      _end.text = e.endDate;
      _reason.text = e.reason;
      if (e.attachmentFileId != null) {
        _attachment = MediaFile(id: e.attachmentFileId!, name: e.attachmentName ?? e.attachmentFileId!);
      }
    }
    _loadTypes();
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _loadTypes() async {
    setState(() => _loadError = null);
    try {
      final types = await _repo.types();
      setState(() {
        _types = types;
        final wanted = widget.existing?.leaveType.id;
        _type = types.where((t) => t.type.id == wanted).firstOrNull ?? (types.isEmpty ? null : types.first);
      });
    } on ApiException catch (e) {
      setState(() => _loadError = e.message);
    }
  }

  Future<void> _pick(TextEditingController field) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: parseDate(field.text) ?? parseDate(_start.text) ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) setState(() => field.text = formatDate(picked));
  }

  Future<void> _submit(AppLocalizations l) async {
    if (!_form.currentState!.validate() || _type == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final existing = widget.existing;
      final created = existing == null
          ? await _repo.apply(
              leaveTypeId: _type!.type.id,
              startDate: _start.text.trim(),
              endDate: _end.text.trim(),
              reason: _reason.text.trim(),
              attachmentFileId: _attachment?.id,
            )
          : await _repo.update(
              existing.id,
              leaveTypeId: _type!.type.id,
              startDate: _start.text.trim(),
              endDate: _end.text.trim(),
              reason: _reason.text.trim(),
              attachmentFileId: _attachment?.id,
            );
      showError(existing != null
          ? l.leaveUpdated
          : created.status == 'APPROVED'
              ? l.leaveApproved
              : l.leaveSent);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      // ATT_041..047: dates, policy limits, overlap, balance — the backend message says which.
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _days(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.existing == null ? l.applyLeave : l.editLeave), centerTitle: true, elevation: 0),
      body: SafeArea(child: _body(l)),
    );
  }

  Widget _body(AppLocalizations l) {
    if (_loadError != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(24), child: Text(_loadError!, textAlign: TextAlign.center)),
          TextButton(onPressed: _loadTypes, child: Text(l.retry)),
        ]),
      );
    }
    final types = _types;
    if (types == null) return const Center(child: CircularProgressIndicator());
    if (types.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.noLeaveTypes)));
    }
    String? date(String? v) => parseDate(v) == null ? l.invalidDate : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TestId(
              TestIds.leaveType,
              child: DropdownButtonFormField<MyLeaveType>(
                initialValue: _type,
                isExpanded: true,
                decoration: appInputDecoration(l.leaveType),
                items: [
                  for (final t in types)
                    DropdownMenuItem(
                      value: t,
                      child: TestId(
                        TestIds.leaveTypeOption(t.type.id),
                        child: Text(
                          '${t.type.name} · ${t.remainingDays == null ? l.noBalanceSynced : l.remainingDays(_days(t.remainingDays!))}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
                onChanged: (t) => setState(() => _type = t),
              ),
            ),
            if (_type?.requiresApproval == false)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.autoApproved, style: const TextStyle(color: Colors.green)),
              ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: TestId(TestIds.leaveStart,
                    child: TextFormField(
                      controller: _start,
                      keyboardType: TextInputType.datetime,
                      decoration: appInputDecoration(l.startDate,
                          suffix: IconButton(
                              icon: const Icon(Icons.calendar_today, size: 18),
                              onPressed: () => _pick(_start))),
                      validator: date,
                    )),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TestId(TestIds.leaveEnd,
                    child: TextFormField(
                      controller: _end,
                      keyboardType: TextInputType.datetime,
                      decoration: appInputDecoration(l.endDate,
                          suffix: IconButton(
                              icon: const Icon(Icons.calendar_today, size: 18),
                              onPressed: () => _pick(_end))),
                      validator: (v) {
                        final invalid = date(v);
                        if (invalid != null) return invalid;
                        final start = parseDate(_start.text);
                        return start != null && parseDate(v)!.isBefore(start) ? l.endBeforeStart : null;
                      },
                    )),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(l.dateHint, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ),
            const SizedBox(height: 16),
            TestId(
              TestIds.leaveAttach,
              child: _attachment == null
                  ? OutlinedButton.icon(
                      onPressed: _uploading ? null : () => _pickAttachment(l),
                      icon: _uploading
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.attach_file),
                      label: Text(_uploading ? l.uploading : l.addAttachment),
                    )
                  : ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.insert_drive_file),
                      title: TestId(TestIds.leaveAttachmentName, child: Text(_attachment!.name)),
                      trailing: IconButton(
                        tooltip: l.removeAttachment,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _attachment = null),
                      ),
                    ),
            ),
            const SizedBox(height: 16),
            TestId(TestIds.leaveReason,
                child: TextFormField(
                  controller: _reason,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: appInputDecoration(l.reason),
                  validator: (v) => (v == null || v.trim().isEmpty) ? l.fieldRequired : null,
                )),
            if (_error != null)
              TestId(TestIds.leaveFormError,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                  )),
            PrimaryButton(
                label: l.submit,
                loading: _sending,
                onPressed: () => _submit(l),
                testId: TestIds.leaveSubmit),
          ],
        ),
      ),
    );
  }
}
