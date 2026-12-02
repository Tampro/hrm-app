import 'package:attendance/features/holidays/data/holiday.dart';
import 'package:attendance/features/holidays/presentation/holidays_page.dart';
import 'package:flutter_test/flutter_test.dart';

Holiday h(String id, String start, String end) =>
    Holiday.fromJson({'id': id, 'name': 'H$id', 'startDate': start, 'endDate': end, 'days': 1});

void main() {
  test('parses the HolidayDto shape', () {
    final x = Holiday.fromJson({
      'id': '9',
      'name': 'Tết Nguyên Đán',
      'category': {'id': '1', 'name': 'Public', 'color': '#E53935'},
      'startDate': '2027-02-05',
      'endDate': '2027-02-12',
      'days': 8,
      'isPaid': true,
      'allBranches': true,
    });
    expect(x.days, 8);
    expect(x.category, 'Public');
    expect(x.paid, isTrue);
  });

  test('upcoming: drops finished ones, keeps the running one, soonest first', () {
    final list = upcomingHolidays([
      h('3', '2027-04-30', '2027-05-01'),
      h('1', '2026-11-01', '2026-11-01'),
      h('2', '2026-12-01', '2026-12-03'),
    ], '2026-12-02');
    expect(list.map((x) => x.id), ['2', '3']);
  });

  test('window is today + 365 days (backend max 400)', () {
    final w = holidayWindow(DateTime(2026, 12, 2));
    expect(w.from, '2026-12-02');
    expect(w.to, '2027-12-02');
  });
}
