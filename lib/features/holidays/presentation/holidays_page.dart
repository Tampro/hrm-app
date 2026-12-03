import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/test_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../leave/data/leave_models.dart';
import '../../leave/presentation/leave_apply_page.dart' show formatDate;
import '../data/holiday.dart';
import '../data/holiday_repository.dart';

/// Today → +365 days (the backend allows 400).
({String from, String to}) holidayWindow(DateTime now) =>
    (from: formatDate(now), to: formatDate(now.add(const Duration(days: 365))));

/// My public holidays for the next 12 months.
class HolidaysPage extends StatefulWidget {
  const HolidaysPage({super.key});

  @override
  State<HolidaysPage> createState() => _HolidaysPageState();
}

class _HolidaysPageState extends State<HolidaysPage> {
  List<Holiday>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final w = holidayWindow(DateTime.now());
      final items = await Get.find<HolidayRepository>().mine(from: w.from, to: w.to);
      if (mounted) setState(() => _items = upcomingHolidays(items, w.from));
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final items = _items;
    return Scaffold(
      appBar: AppBar(title: Text(l.holidays), centerTitle: true, elevation: 0),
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
                          TestId(TestIds.holidaysEmpty,
                              child: Padding(
                                  padding: const EdgeInsets.all(32), child: Center(child: Text(l.noHolidays)))),
                        ])
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [for (final h in items) HolidayTile(holiday: h)],
                        ),
                ),
    );
  }
}

class HolidayTile extends StatelessWidget {
  const HolidayTile({super.key, required this.holiday});

  final Holiday holiday;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final h = holiday;
    final color = LeaveTypeRef(id: '', name: '', color: h.categoryColor).colorValue;
    final range = h.startDate == h.endDate ? h.startDate : '${h.startDate} → ${h.endDate}';
    return TestId(
      TestIds.holidayItem(h.id),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(backgroundColor: color, child: const Icon(Icons.celebration, color: Colors.white)),
          title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text([
            range,
            l.holidayDays('${h.days}'),
            if (h.category != null) h.category!,
            if (!h.paid) l.unpaidHoliday,
          ].join(' · ')),
        ),
      ),
    );
  }
}
