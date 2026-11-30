import 'package:fitstreak/core/time/day_key.dart';
import 'package:flutter_test/flutter_test.dart';

/// DayKey is the one thing every other feature depends on being right.
/// A bug here means duplicate day documents and streaks that break
/// silently, so it gets the heaviest test coverage in the app.
void main() {
  group('formatting', () {
    test('pads month and day to two digits', () {
      expect(DayKey.from(DateTime(2026, 3, 7)).value, '2026-03-07');
    });

    test('drops the time component', () {
      final morning = DayKey.from(DateTime(2026, 3, 7, 0, 0, 1));
      final night = DayKey.from(DateTime(2026, 3, 7, 23, 59, 59));
      expect(morning, night);
    });

    test('sorts lexicographically in chronological order', () {
      final keys = [
        DayKey.from(DateTime(2026, 12, 1)),
        DayKey.from(DateTime(2026, 2, 9)),
        DayKey.from(DateTime(2025, 11, 30)),
      ]..sort();
      expect(
        keys.map((k) => k.value),
        ['2025-11-30', '2026-02-09', '2026-12-01'],
      );
    });
  });

  group('parse', () {
    test('round-trips', () {
      expect(DayKey.parse('2026-03-07').value, '2026-03-07');
    });

    test('exposes local midnight', () {
      expect(DayKey.parse('2026-03-07').startOfDay, DateTime(2026, 3, 7));
    });

    test('rejects a malformed string', () {
      expect(() => DayKey.parse('2026-3-7'), throwsFormatException);
      expect(() => DayKey.parse('07/03/2026'), throwsFormatException);
      expect(() => DayKey.parse(''), throwsFormatException);
      expect(() => DayKey.parse('2026-03-07T10:00:00'), throwsFormatException);
    });

    test('rejects a day that does not exist instead of rolling it over', () {
      // DateTime(2026, 2, 31) silently becomes March 3rd. A corrupt
      // document ID must fail loudly rather than land on the wrong day.
      expect(() => DayKey.parse('2026-02-31'), throwsFormatException);
      expect(() => DayKey.parse('2026-13-01'), throwsFormatException);
      expect(() => DayKey.parse('2026-00-10'), throwsFormatException);
    });

    test('accepts a real leap day and rejects a fake one', () {
      expect(DayKey.parse('2024-02-29').value, '2024-02-29');
      expect(() => DayKey.parse('2026-02-29'), throwsFormatException);
    });
  });

  group('arithmetic', () {
    test('crosses a month boundary', () {
      expect(DayKey.parse('2026-01-31').next.value, '2026-02-01');
      expect(DayKey.parse('2026-02-01').previous.value, '2026-01-31');
    });

    test('crosses a year boundary', () {
      expect(DayKey.parse('2025-12-31').next.value, '2026-01-01');
      expect(DayKey.parse('2026-01-01').previous.value, '2025-12-31');
    });

    test('crosses a leap day', () {
      expect(DayKey.parse('2024-02-28').next.value, '2024-02-29');
      expect(DayKey.parse('2024-02-29').next.value, '2024-03-01');
      expect(DayKey.parse('2026-02-28').next.value, '2026-03-01');
    });

    test('addDays composes', () {
      expect(DayKey.parse('2026-03-07').addDays(30).value, '2026-04-06');
      expect(DayKey.parse('2026-03-07').addDays(-7).value, '2026-02-28');
      expect(DayKey.parse('2026-03-07').addDays(0).value, '2026-03-07');
    });

    test('daysSince counts calendar days in both directions', () {
      final a = DayKey.parse('2026-03-01');
      final b = DayKey.parse('2026-03-08');
      expect(b.daysSince(a), 7);
      expect(a.daysSince(b), -7);
      expect(a.daysSince(a), 0);
    });

    test('daysSince spans a leap year correctly', () {
      expect(
        DayKey.parse('2025-01-01').daysSince(DayKey.parse('2024-01-01')),
        366,
      );
      expect(
        DayKey.parse('2027-01-01').daysSince(DayKey.parse('2026-01-01')),
        365,
      );
    });

    test('endOfDay is the next midnight, the exclusive range bound', () {
      expect(DayKey.parse('2026-03-07').endOfDay, DateTime(2026, 3, 8));
    });
  });

  group('windows', () {
    test('lastDays returns count days, oldest first, ending at this day', () {
      final week = DayKey.parse('2026-03-07').lastDays(7);
      expect(week.length, 7);
      expect(week.first.value, '2026-03-01');
      expect(week.last.value, '2026-03-07');
    });

    test('lastDays(1) is just this day', () {
      expect(
        DayKey.parse('2026-03-07').lastDays(1).single.value,
        '2026-03-07',
      );
    });

    test('lastDays crosses a month boundary', () {
      final week = DayKey.parse('2026-03-02').lastDays(7);
      expect(week.first.value, '2026-02-24');
      expect(week.last.value, '2026-03-02');
    });

    test('range is inclusive at both ends', () {
      final days = DayKey.range(
        DayKey.parse('2026-03-01'),
        DayKey.parse('2026-03-04'),
      );
      expect(
        days.map((d) => d.value),
        ['2026-03-01', '2026-03-02', '2026-03-03', '2026-03-04'],
      );
    });

    test('range of one day has one entry', () {
      final single = DayKey.parse('2026-03-01');
      expect(DayKey.range(single, single).single, single);
    });

    test('a backwards range is empty, not an error', () {
      expect(
        DayKey.range(DayKey.parse('2026-03-04'), DayKey.parse('2026-03-01')),
        isEmpty,
      );
    });
  });

  group('identity', () {
    test('two keys for the same day are equal and share a hash', () {
      final a = DayKey.parse('2026-03-07');
      final b = DayKey.from(DateTime(2026, 3, 7, 15, 30));
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect({a, b}.length, 1);
    });

    test('different days are not equal', () {
      expect(DayKey.parse('2026-03-07'), isNot(DayKey.parse('2026-03-08')));
    });

    test('toString is the key itself, so it is safe in a document path', () {
      expect(DayKey.parse('2026-03-07').toString(), '2026-03-07');
    });
  });

  group('labels', () {
    test('weekday label matches the calendar', () {
      // 2026-03-07 is a Saturday.
      expect(DayKey.parse('2026-03-07').weekday, DateTime.saturday);
      expect(DayKey.parse('2026-03-07').shortWeekdayLabel, 'Sa');
      expect(DayKey.parse('2026-03-09').shortWeekdayLabel, 'Mo');
      expect(DayKey.parse('2026-03-08').shortWeekdayLabel, 'Su');
    });

    test('a week of labels has no gaps or repeats', () {
      final labels = DayKey.parse('2026-03-08')
          .lastDays(7)
          .map((d) => d.shortWeekdayLabel)
          .toList();
      expect(labels, ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su']);
    });
  });

  group('today', () {
    test('is the day DateTime.now() falls on', () {
      final now = DateTime.now();
      expect(DayKey.today(), DayKey.from(now));
      expect(DayKey.today().isToday, isTrue);
    });

    test('neighbours of today are not today', () {
      expect(DayKey.today().next.isToday, isFalse);
      expect(DayKey.today().previous.isToday, isFalse);
    });
  });
}
