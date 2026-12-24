/// Calendar-date helpers (`YYYY-MM-DD`, as the API expects).
abstract final class Dates {
  static String iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
}

/// A calendar date range (inclusive).
class DateRange {
  const DateRange(this.from, this.to);
  final DateTime from;
  final DateTime to;

  factory DateRange.today(DateTime now) => DateRange(Dates.day(now), Dates.day(now));
  factory DateRange.yesterday(DateTime now) {
    final d = Dates.day(now).subtract(const Duration(days: 1));
    return DateRange(d, d);
  }

  /// The last [days] days including today.
  factory DateRange.lastDays(DateTime now, int days) => DateRange(Dates.day(now).subtract(Duration(days: days - 1)), Dates.day(now));

  factory DateRange.thisMonth(DateTime now) => DateRange(DateTime(now.year, now.month), Dates.day(now));

  Map<String, String> toQuery() => {'from': Dates.iso(from), 'to': Dates.iso(to)};

  @override
  bool operator ==(Object other) => other is DateRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);
}
