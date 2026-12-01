import 'package:flutter/foundation.dart';

import '../../../core/time/day_key.dart';

/// One day's aggregate, read from `users/{uid}/dailyLogs/{yyyy-MM-dd}`.
///
/// Read-only. Steps, water and habit ticks are each written by their own
/// feature; this is the same document seen from the other side, which is
/// what the Progress charts and the streak count need.
@immutable
final class DailyLog {
  const DailyLog({
    required this.day,
    required this.steps,
    required this.waterMl,
    required this.distanceM,
    required this.calories,
    required this.habitProgress,
  });

  /// A day with nothing logged. The chart needs a point for every day in
  /// the range, including the ones the user never opened the app on.
  factory DailyLog.empty(DayKey day) => DailyLog(
        day: day,
        steps: 0,
        waterMl: 0,
        distanceM: 0,
        calories: 0,
        habitProgress: const <String, int>{},
      );

  final DayKey day;
  final int steps;
  final int waterMl;
  final double distanceM;
  final double calories;

  /// `{habitId: value}` for that day.
  final Map<String, int> habitProgress;

  bool get isEmpty => steps == 0 && waterMl == 0 && habitProgress.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is DailyLog &&
      other.day == day &&
      other.steps == steps &&
      other.waterMl == waterMl &&
      other.distanceM == distanceM &&
      other.calories == calories &&
      mapEquals(other.habitProgress, habitProgress);

  @override
  int get hashCode => Object.hash(
        day,
        steps,
        waterMl,
        distanceM,
        calories,
        Object.hashAllUnordered(habitProgress.entries.map((e) => (e.key, e.value))),
      );
}

/// Consecutive days, ending today or yesterday, on which the step goal was
/// met.
///
/// Yesterday counts as the end of a live streak on purpose: at 9am you have
/// not had a chance to walk yet, and a streak that resets every midnight
/// would read as broken for most of the morning.
///
/// A pure function over a day map so it can be unit-tested without
/// Firestore, the same shape as `StepReconciler`.
abstract final class StreakMath {
  static int currentStreak({
    required Map<String, DailyLog> logsByDay,
    required int stepGoal,
    required DayKey today,
  }) {
    if (stepGoal <= 0) return 0;

    bool met(DayKey day) {
      final log = logsByDay[day.value];
      return log != null && log.steps >= stepGoal;
    }

    // Start at today if it is already done, otherwise at yesterday; if
    // neither is done the streak is over.
    var cursor = met(today)
        ? today
        : met(today.previous)
            ? today.previous
            : null;
    if (cursor == null) return 0;

    var length = 0;
    // 365 is a hard ceiling rather than a `while (true)`: the range we read
    // is at most a few weeks long, so anything past it would be counting
    // days we never loaded.
    for (var i = 0; i < 365 && met(cursor!); i++) {
      length++;
      cursor = cursor.previous;
    }
    return length;
  }

  /// How many of [habitCount] habits were completed on [log], given each
  /// habit's target. Used for the "habits" chart series.
  static int habitsCompleted({
    required DailyLog log,
    required Map<String, int> targetsByHabitId,
  }) {
    var done = 0;
    for (final entry in targetsByHabitId.entries) {
      final value = log.habitProgress[entry.key] ?? 0;
      if (entry.value > 0 && value >= entry.value) done++;
    }
    return done;
  }
}
