import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/open_link.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../data/notification_models.dart';
import '../data/notification_repository.dart';

/// Content may be HTML from the CMS editor: show it as plain text.
String plainText(String? html) => (html ?? '')
    .replaceAll(RegExp(r'<br\s*/?>|</p>|</li>', caseSensitive: false), '\n')
    .replaceAll(RegExp(r'<[^>]+>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// One announcement (`/org/announcements/my/{id}`; opening it counts me as a viewer).
class AnnouncementPage extends StatefulWidget {
  const AnnouncementPage({super.key, required this.summary});

  final Announcement summary;

  @override
  State<AnnouncementPage> createState() => _AnnouncementPageState();
}

class _AnnouncementPageState extends State<AnnouncementPage> {
  Announcement? _detail;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final d = await Get.find<NotificationRepository>().announcement(widget.summary.id);
      if (mounted) setState(() => _detail = d);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final a = _detail ?? widget.summary;
    return Scaffold(
      appBar: AppBar(title: Text(l.companyNews)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(a.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, children: [
            if (a.category != null) Chip(label: Text(a.category!)),
            if (a.highPriority) Chip(label: Text(l.highPriority)),
          ]),
          Text('${a.startDate ?? ''} → ${a.endDate ?? ''}', style: const TextStyle(color: Colors.grey)),
          const Divider(height: 24),
          if (_error != null)
            Column(children: [
              Text(_error!),
              TextButton(onPressed: _load, child: Text(l.retry)),
            ])
          else if (_detail == null)
            const Center(child: CircularProgressIndicator())
          else
            TestId(TestIds.newsContent,
                child: SelectableText(plainText(a.content ?? a.contentPreview))),
          if (a.attachments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(l.attachments, style: const TextStyle(fontWeight: FontWeight.bold)),
            for (final f in a.attachments)
              ListTile(
                leading: const Icon(Icons.attach_file),
                title: Text(f.name),
                onTap: () => openLink(f.viewUrl ?? f.downloadUrl, onError: () => showError(l.cannotOpenFile)),
              ),
          ],
        ],
      ),
    );
  }
}
