import 'package:flutter_test/flutter_test.dart';

import 'package:hana_kiyotaka_study_os/utils/date_utils.dart';

void main() {
  test('date keys and parsing round-trip', () {
    final date = DateTime(2026, 11, 29);
    expect(dateKey(date), '2026-11-29');
    expect(parseDateKey('2026-11-29'), date);
  });

  test('week starts on Monday', () {
    expect(startOfWeek(DateTime(2026, 11, 29)), DateTime(2026, 11, 23));
  });

  test('clock and minute formatting', () {
    expect(formatClock(1500), '25:00');
    expect(formatMinutes(150, compact: true), '2h30');
    expect(formatHours(2.5), '2.5h');
  });

  test('month grid always has six weeks', () {
    expect(monthGrid(DateTime(2026, 2, 14)).length, 42);
  });
}
