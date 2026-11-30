import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A single calendar day in the user's local timezone, written `yyyy-MM-dd`.
///
/// Everything in FitStreak is bucketed by day: steps, water, habit ticks,
/// streaks. If two parts of the app disagree about when "today" begins you
/// get duplicate day documents and streaks that quietly break. So there is
/// one rule in this codebase:
///
/// **nothing formats or parses a calendar date except this class.**
///
/// The string form is also the Firestore document ID for that day's log,
/// which is what makes writes idempotent: logging water twice updates one
/// document instead of creating two.
@immutable
final class DayKey implements Comparable<DayKey> {
  const DayKey._(this.value, this.startOfDay);

  /// The day [moment] falls on. The time component is dropped, so
  /// `DayKey.from(anyMomentToday) == DayKey.today()`.
  factory DayKey.from(DateTime moment) {
    final midnight = DateTime(moment.year, moment.month, moment.day);
    return DayKey._(_format(midnight), midnight);
  }

  factory DayKey.today() => DayKey.from(DateTime.now());

  /// Parses `yyyy-MM-dd`.
  ///
  /// Throws [FormatException] on anything else, including dates that don't
  /// exist like `2026-02-31` (which `DateTime` would silently roll into
  /// March). A corrupt document ID should fail loudly, not become day zero.
  factory DayKey.parse(String value) {
    if (!_pattern.hasMatch(value)) {
      throw FormatException('Not a yyyy-MM-dd day key', value);
    }
    final parts = value.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('No such calendar day', value);
    }
    return DayKey._(value, date);
  }

  static final RegExp _pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  /// `yyyy-MM-dd`. Safe to use as a Firestore document ID and to sort
  /// lexicographically, which is the same as sorting chronologically.
  final String value;

  /// Local midnight at the start of this day.
  final DateTime startOfDay;

  int get year => startOfDay.year;
  int get month => startOfDay.month;
  int get day => startOfDay.day;

  /// `DateTime.monday` == 1 ... `DateTime.sunday` == 7.
  int get weekday => startOfDay.weekday;

  /// Local midnight at the start of the *next* day. Use this as the
  /// exclusive upper bound of a range query, never `startOfDay + 24h`.
  DateTime get endOfDay => next.startOfDay;

  /// Calendar arithmetic, not clock arithmetic.
  ///
  /// Built from the date components rather than `add(Duration(days: n))`,
  /// because on a daylight-saving boundary a "day" is 23 or 25 hours long
  /// and duration maths lands on the wrong date.
  DayKey addDays(int days) => DayKey.from(DateTime(year, month, day + days));

  DayKey get previous => addDays(-1);
  DayKey get next => addDays(1);

  bool get isToday => this == DayKey.today();

  /// Whole calendar days from [other] to this day; negative if [other] is
  /// later. Counts civil days via UTC so daylight saving cannot skew it.
  int daysSince(DayKey other) => DateTime.utc(year, month, day)
      .difference(DateTime.utc(other.year, other.month, other.day))
      .inDays;

  /// The [count] most recent days ending at this one, oldest first.
  ///
  /// `DayKey.today().lastDays(7)` is exactly the window the weekly chart
  /// and the streak calculation both need.
  List<DayKey> lastDays(int count) {
    assert(count > 0, 'lastDays needs a positive count');
    return List<DayKey>.generate(
      count,
      (i) => addDays(i - (count - 1)),
      growable: false,
    );
  }

  /// Every day from [from] to [to] inclusive, oldest first. Empty if the
  /// range is backwards.
  static List<DayKey> range(DayKey from, DayKey to) {
    final span = to.daysSince(from);
    if (span < 0) return const <DayKey>[];
    return List<DayKey>.generate(span + 1, from.addDays, growable: false);
  }

  /// Two-letter weekday for chart axes. Hand-written so the app does not
  /// need `intl` just to label seven bars.
  String get shortWeekdayLabel => const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'][weekday - 1];

  static String _format(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  int compareTo(DayKey other) => value.compareTo(other.value);

  @override
  bool operator ==(Object other) => other is DayKey && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// Today, as a provider, for two reasons: screens rebuild when the day rolls
/// over, and tests can pin the date by overriding [todayProvider] with a
/// `Notifier<DayKey>` whose `build()` returns a fixed [DayKey].
///
/// A plain `Provider` would never update once read. This schedules a
/// one-shot `Timer` to the next local midnight, updates its state, and
/// reschedules — so the step ring (and anything else watching "today")
/// rolls over live instead of only on the next app restart.
final todayProvider = NotifierProvider<TodayNotifier, DayKey>(TodayNotifier.new);

class TodayNotifier extends Notifier<DayKey> {
  Timer? _midnightTimer;

  @override
  DayKey build() {
    ref.onDispose(() => _midnightTimer?.cancel());
    final today = DayKey.today();
    _scheduleMidnightRollover(today);
    return today;
  }

  void _scheduleMidnightRollover(DayKey today) {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    _midnightTimer = Timer(today.endOfDay.difference(now), () {
      final today = DayKey.today();
      state = today;
      _scheduleMidnightRollover(today);
    });
  }
}
