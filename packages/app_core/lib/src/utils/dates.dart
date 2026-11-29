/// Date helpers that are safe across daylight-saving changes.
///
/// Never use `Duration(days: n)` to move between calendar days: on DST
/// transition days a day is 23 or 25 hours long. Always rebuild the date from
/// its components instead.
abstract final class Dates {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static DateTime today([DateTime? now]) => dateOnly(now ?? DateTime.now());

  static DateTime addDays(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Whole calendar days from [from] to [to] (negative when [to] is earlier).
  static int daysBetween(DateTime from, DateTime to) {
    final a = DateTime.utc(from.year, from.month, from.day);
    final b = DateTime.utc(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  /// Compact sortable key for a calendar day, e.g. `20261129`.
  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}'
      '${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime parseDayKey(String key) => DateTime(
    int.parse(key.substring(0, 4)),
    int.parse(key.substring(4, 6)),
    int.parse(key.substring(6, 8)),
  );

  /// Monday of the week containing [d] (ISO weeks start on Monday).
  static DateTime startOfWeek(DateTime d) =>
      addDays(dateOnly(d), -(d.weekday - DateTime.monday));

  /// The last [count] days ending with [end] (inclusive), oldest first.
  static List<DateTime> lastDays(int count, {DateTime? end}) {
    final last = dateOnly(end ?? DateTime.now());
    return [for (var i = count - 1; i >= 0; i--) addDays(last, -i)];
  }
}
