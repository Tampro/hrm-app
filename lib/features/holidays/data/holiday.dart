/// `GET /org/me/holidays` item: a public holiday of my branch (or all branches).
class Holiday {
  Holiday({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.days = 1,
    this.category,
    this.categoryColor,
    this.description,
    this.paid = true,
  });

  final String id;
  final String name;

  /// `YYYY-MM-DD`
  final String startDate;
  final String endDate;
  final int days;
  final String? category;
  final String? categoryColor;
  final String? description;
  final bool paid;

  factory Holiday.fromJson(Map<String, dynamic> json) {
    final category = json['category'] is Map ? json['category'] as Map : null;
    return Holiday(
      id: '${json['id']}',
      name: (json['name'] as String?) ?? '',
      startDate: (json['startDate'] as String?) ?? '',
      endDate: (json['endDate'] as String?) ?? (json['startDate'] as String?) ?? '',
      days: (json['days'] as num?)?.toInt() ?? 1,
      category: category?['name'] as String?,
      categoryColor: category?['color'] as String?,
      description: json['description'] as String?,
      paid: json['isPaid'] != false,
    );
  }
}

/// Holidays not finished before [today] (`YYYY-MM-DD`), soonest first.
List<Holiday> upcomingHolidays(List<Holiday> all, String today) =>
    all.where((h) => h.endDate.compareTo(today) >= 0).toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
