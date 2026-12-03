import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/open_link.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/employee/data/employee.dart';
import 'package:attendance/features/employee/data/employee_repository.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

/// My Profile → Documents: files HR attached to my profile, and the letters
/// the company generates for me (APP-BE-05).
class DocumentsTab extends StatefulWidget {
  const DocumentsTab({super.key});

  @override
  State<DocumentsTab> createState() => _DocumentsTabState();
}

class _DocumentsTabState extends State<DocumentsTab> {
  final _repo = Get.find<EmployeeRepository>();
  List<EmployeeDocument>? _docs;
  String? _error;
  LetterType? _downloading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final docs = await _repo.myDocuments();
      if (mounted) setState(() => _docs = docs);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  Future<void> _openLetter(LetterType type, AppLocalizations l) async {
    setState(() => _downloading = type);
    try {
      final lang = Localizations.localeOf(context).languageCode == 'vi' ? 'vi' : 'en';
      final bytes = await _repo.letter(type, lang: lang);
      if (!await openBytes(bytes, '${type.name.toLowerCase()}.pdf')) showError(l.cannotOpenFile);
    } on ApiException catch (e) {
      showError(e.message);
    } finally {
      if (mounted) setState(() => _downloading = null);
    }
  }

  String _letterName(LetterType t, AppLocalizations l) => switch (t) {
        LetterType.JOINING_LETTER => l.letterJoining,
        LetterType.EXPERIENCE_CERTIFICATE => l.letterExperience,
        LetterType.NOC => l.letterNoc,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final docs = _docs;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l.letters, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            for (final t in LetterType.values)
              TestId(
                TestIds.letter(t.name),
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: AppColors.accent),
                  title: Text(_letterName(t, l)),
                  trailing: _downloading == t
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.download),
                  onTap: _downloading == null ? () => _openLetter(t, l) : null,
                ),
              ),
            const Divider(height: 32),
            Text(l.myDocuments, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            if (_error != null)
              Column(children: [
                Padding(padding: const EdgeInsets.all(16), child: Text(_error!, textAlign: TextAlign.center)),
                TextButton(onPressed: _load, child: Text(l.retry)),
              ])
            else if (docs == null)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
            else if (docs.isEmpty)
              TestId(TestIds.documentsEmpty,
                  child: Padding(padding: const EdgeInsets.all(16), child: Text(l.noDocuments)))
            else
              for (final d in docs)
                TestId(
                  TestIds.documentItem(d.id),
                  child: ListTile(
                    leading: const Icon(Icons.description),
                    title: Text(d.documentType ?? d.fileName),
                    subtitle: Text([
                      d.fileName,
                      if (d.expired) l.expired else if (d.expiryDate != null) l.expiresOn(d.expiryDate!),
                      if (d.verified) l.verified,
                    ].join(' · ')),
                    trailing: const Icon(Icons.open_in_new),
                    onTap: () => openLink(d.viewUrl ?? d.downloadUrl, onError: () => showError(l.cannotOpenFile)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
