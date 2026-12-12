/// A calendar date in the user's own time zone. Structurally the same record
/// as the Verse of the Day's `LocalDate`, so values pass between the two.
typedef MemoryDay = ({int year, int month, int day});

/// `2026-12-10`: how days are stored (review due dates, practice days).
/// Sorts in date order as plain text.
String memoryDayKey(MemoryDay day) =>
    '${day.year.toString().padLeft(4, '0')}-'
    '${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

/// Reads [memoryDayKey]'s format; null for anything else.
MemoryDay? parseMemoryDay(String? key) {
  if (key == null) return null;
  final match = _dayPattern.firstMatch(key);
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  return (year: year, month: month, day: day);
}

final _dayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// The local date of [time].
MemoryDay memoryDayOf(DateTime time) {
  final local = time.toLocal();
  return (year: local.year, month: local.month, day: local.day);
}

/// [day] moved by [days]; DateTime handles month ends and leap years.
MemoryDay addMemoryDays(MemoryDay day, int days) {
  final d = DateTime(day.year, day.month, day.day + days);
  return (year: d.year, month: d.month, day: d.day);
}

/// Whole days from [from] to [to], negative when [to] is earlier. Counted in
/// UTC so a clock change in between never makes a day 23 or 25 hours long.
int memoryDaysBetween(MemoryDay from, MemoryDay to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
