import 'package:intl/intl.dart';

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime? a, DateTime? b) {
  if (a == null || b == null) return false;
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool isSameMonth(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;

DateTime startOfWeek(DateTime d) {
  final day = dateOnly(d);
  return day.subtract(Duration(days: day.weekday - 1));
}

DateTime startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);
DateTime endOfMonth(DateTime d) => DateTime(d.year, d.month + 1, 0);
DateTime addMonths(DateTime d, int months) => DateTime(d.year, d.month + months, 1);
DateTime addDays(DateTime d, int days) => dateOnly(d).add(Duration(days: days));

int daysInMonth(DateTime d) => DateTime(d.year, d.month + 1, 0).day;

/// Monday-first grid that always has six full weeks.
List<DateTime> monthGrid(DateTime month) {
  final first = startOfMonth(month);
  final gridStart = first.subtract(Duration(days: first.weekday - 1));
  return List.generate(42, (i) => gridStart.add(Duration(days: i)));
}

String greetingFor(DateTime now) {
  final h = now.hour;
  if (h < 5) return 'Still up';
  if (h < 12) return 'Good morning';
  if (h < 17) return 'Good afternoon';
  if (h < 21) return 'Good evening';
  return 'Good night';
}

String two(int n) => n.toString().padLeft(2, '0');

String dateKey(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

DateTime? parseDateKey(String? value) {
  if (value == null || value.isEmpty) return null;
  final parts = value.split('-');
  if (parts.length != 3) return null;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}

String formatMinutes(int minutes, {bool compact = false}) {
  if (minutes <= 0) return compact ? '0m' : '0m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return compact ? '${h}h${m.toString().padLeft(2, '0')}' : '${h}h ${m}m';
}

String formatHours(double hours, {int digits = 1}) {
  if (hours <= 0) return '0h';
  if (hours < 1) return '${(hours * 60).round()}m';
  return '${hours.toStringAsFixed(digits)}h';
}

String formatClock(int totalSeconds) {
  final s = totalSeconds.clamp(0, 359999);
  final h = s ~/ 3600;
  final m = (s % 3600) ~/ 60;
  final sec = s % 60;
  if (h > 0) return '$h:${two(m)}:${two(sec)}';
  return '${two(m)}:${two(sec)}';
}

String relativeDayLabel(DateTime date, DateTime now) {
  final today = dateOnly(now);
  final d = dateOnly(date);
  final diff = d.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff > 1 && diff < 7) return DateFormat('EEEE').format(d);
  return DateFormat('MMM d').format(d);
}

String fullDate(DateTime d) => DateFormat('EEEE, MMMM d').format(d);
String shortDate(DateTime d) => DateFormat('MMM d').format(d);
String mediumDate(DateTime d) => DateFormat('MMM d, yyyy').format(d);
String monthYear(DateTime d) => DateFormat('MMMM yyyy').format(d);
String monthShort(DateTime d) => DateFormat('MMM').format(d);
String weekdayShort(DateTime d) => DateFormat('EEE').format(d);
String weekdayNarrow(DateTime d) => DateFormat('E').format(d);
String timeLabel(DateTime d) => DateFormat('h:mm a').format(d);
String dateTimeLabel(DateTime d) => DateFormat('MMM d · h:mm a').format(d);

String rangeLabel(DateTime start, DateTime end) {
  if (isSameMonth(start, end)) {
    return '${DateFormat('MMM d').format(start)} – ${DateFormat('d').format(end)}';
  }
  return '${DateFormat('MMM d').format(start)} – ${DateFormat('MMM d').format(end)}';
}

String scopePeriodLabel(String scope, DateTime anchor) {
  switch (scope) {
    case 'daily':
      return DateFormat('EEEE, MMM d').format(anchor);
    case 'weekly':
      final start = startOfWeek(anchor);
      final end = start.add(const Duration(days: 6));
      return rangeLabel(start, end);
    case 'monthly':
      return monthYear(anchor);
    default:
      return shortDate(anchor);
  }
}

String weekRangeLabel(DateTime anchor) {
  final start = startOfWeek(anchor);
  final end = start.add(const Duration(days: 6));
  return rangeLabel(start, end);
}

List<DateTime> lastNDays(int n, {DateTime? end}) {
  final last = dateOnly(end ?? DateTime.now());
  return List.generate(n, (i) => last.subtract(Duration(days: n - 1 - i)));
}

String compactDurationLabel(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

String plural(int count, String singular, [String? plural]) {
  return count == 1 ? singular : (plural ?? '${singular}s');
}
