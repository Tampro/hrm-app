import 'package:attendance/core/network/api_exception.dart';
import 'package:attendance/core/ui/app_theme.dart';
import 'package:attendance/core/ui/test_ids.dart';
import 'package:attendance/features/notifications/data/notification_models.dart';
import 'package:attendance/features/notifications/data/notification_repository.dart';
import 'package:attendance/features/notifications/presentation/announcement_page.dart';
import 'package:attendance/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// My notification feed and company news. Opened from the bell on Home;
/// pops when closed so Home refreshes the unread badge.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final _repo = Get.find<NotificationRepository>();
  List<FeedItem>? _feed;
  List<Announcement>? _news;
  String? _feedError;
  String? _newsError;

  @override
  void initState() {
    super.initState();
    _loadFeed();
    _loadNews();
  }

  Future<void> _loadFeed() async {
    setState(() => _feedError = null);
    try {
      final feed = await _repo.feed();
      if (mounted) setState(() => _feed = feed);
    } on ApiException catch (e) {
      if (mounted) setState(() => _feedError = e.message);
    }
  }

  Future<void> _loadNews() async {
    setState(() => _newsError = null);
    try {
      final news = await _repo.announcements();
      if (mounted) setState(() => _news = news);
    } on ApiException catch (e) {
      if (mounted) setState(() => _newsError = e.message);
    }
  }

  Future<void> _markRead(FeedItem item) async {
    if (item.read) return;
    try {
      await _repo.markRead(item.id);
      setState(() => _feed = [for (final f in _feed!) f.id == item.id ? f.copyRead() : f]);
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await _repo.markAllRead();
      await _loadFeed();
    } on ApiException catch (e) {
      showError(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final hasUnread = _feed?.any((f) => !f.read) ?? false;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.notifications, style: const TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            if (hasUnread)
              TestId(TestIds.markAllRead,
                  child: IconButton(
                      tooltip: l.markAllRead, icon: const Icon(Icons.done_all), onPressed: _markAllRead)),
          ],
          bottom: TabBar(labelColor: Colors.black, tabs: [
            TestId(TestIds.tabNotifications, child: Tab(text: l.notifications)),
            TestId(TestIds.tabNews, child: Tab(text: l.companyNews)),
          ]),
        ),
        body: TabBarView(children: [_feedTab(l), _newsTab(l)]),
      ),
    );
  }

  Widget _retry(String message, VoidCallback onRetry, AppLocalizations l) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(padding: const EdgeInsets.all(24), child: Text(message, textAlign: TextAlign.center)),
          TextButton(onPressed: onRetry, child: Text(l.retry)),
        ]),
      );

  Widget _feedTab(AppLocalizations l) {
    if (_feedError != null) return _retry(_feedError!, _loadFeed, l);
    final feed = _feed;
    if (feed == null) return const Center(child: CircularProgressIndicator());
    final time = DateFormat.yMd(Localizations.localeOf(context).toLanguageTag()).add_Hm();
    return RefreshIndicator(
      onRefresh: _loadFeed,
      child: feed.isEmpty
          ? ListView(children: [
              TestId(TestIds.notificationsEmpty,
                  child: Padding(
                      padding: const EdgeInsets.all(32), child: Center(child: Text(l.noNotifications)))),
            ])
          : ListView.separated(
              itemCount: feed.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final f = feed[i];
                return TestId(
                  TestIds.feedItem(f.id),
                  child: ListTile(
                    leading: Icon(f.read ? Icons.notifications_none : Icons.notifications_active,
                        color: f.read ? Colors.grey : AppColors.accent),
                    title: Text(f.title,
                        style: TextStyle(fontWeight: f.read ? FontWeight.normal : FontWeight.bold)),
                    subtitle: f.createdAt == null ? null : Text(time.format(f.createdAt!)),
                    onTap: () => _markRead(f),
                  ),
                );
              },
            ),
    );
  }

  Widget _newsTab(AppLocalizations l) {
    if (_newsError != null) return _retry(_newsError!, _loadNews, l);
    final news = _news;
    if (news == null) return const Center(child: CircularProgressIndicator());
    return RefreshIndicator(
      onRefresh: _loadNews,
      child: news.isEmpty
          ? ListView(children: [
              Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(l.noNews))),
            ])
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final a in news)
                  TestId(
                    TestIds.newsItem(a.id),
                    child: Card(
                      child: ListTile(
                        leading: Icon(a.highPriority ? Icons.priority_high : Icons.campaign,
                            color: a.highPriority ? Colors.redAccent : AppColors.accent),
                        title: Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          [a.category, a.shortDescription ?? a.contentPreview]
                              .whereType<String>()
                              .where((s) => s.isNotEmpty)
                              .join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Get.to(() => AnnouncementPage(summary: a)),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
