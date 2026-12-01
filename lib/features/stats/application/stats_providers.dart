import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/time/day_key.dart';
import '../../auth/auth.dart';
import '../../habits/application/habit_providers.dart';
import '../../profile/application/user_profile_providers.dart';
import '../data/daily_log_repository.dart';
import '../models/daily_log.dart';

/// Which window the Progress screen is showing.
enum StatsRange {
  week(7, 'Week'),
  month(30, 'Month');

  const StatsRange(this.days, this.label);

  final int days;
  final String label;
}

/// The selected range. A plain notifier because it is pure UI state that
/// three widgets on the screen have to agree on.
class StatsRangeController extends Notifier<StatsRange> {
  @override
  StatsRange build() => StatsRange.week;

  void set(StatsRange range) => state = range;
}

final statsRangeProvider =
    NotifierProvider<StatsRangeController, StatsRange>(StatsRangeController.new);

/// Logs for the selected range, keyed by day. Re-subscribes when the range
/// changes or the day rolls over.
final rangeLogsProvider = StreamProvider<Map<String, DailyLog>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  if (uid == null) return Stream.value(const <String, DailyLog>{});

  final today = ref.watch(todayProvider);
  final range = ref.watch(statsRangeProvider);

  return ref.watch(dailyLogRepositoryProvider).watchRange(
        uid: uid,
        from: today.addDays(-(range.days - 1)),
        to: today,
      );
});

/// The streak window is always 30 days regardless of the chart range, so
/// switching the chart to "week" does not shorten the streak the badge
/// shows.
final streakLogsProvider = StreamProvider<Map<String, DailyLog>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  if (uid == null) return Stream.value(const <String, DailyLog>{});

  final today = ref.watch(todayProvider);
  return ref.watch(dailyLogRepositoryProvider).watchRange(
        uid: uid,
        from: today.addDays(-_streakWindowDays),
        to: today,
      );
});

const int _streakWindowDays = 30;

/// Today's step-goal streak.
///
/// A derived `Provider`, not a `select` at the widget: three widgets read it
/// and it recomputes only when the day logs or the goal actually change.
/// Emitting an `int` means the streak badge rebuilds on a change of streak,
/// not on every Firestore snapshot.
final currentStreakProvider = Provider<int>((ref) {
  final logs = ref.watch(streakLogsProvider).value;
  if (logs == null) return 0;

  final goal = ref.watch(userProfileProvider).value?.stepGoal ??
      AppConfig.defaultStepGoal;

  return StreakMath.currentStreak(
    logsByDay: logs,
    stepGoal: goal,
    today: ref.watch(todayProvider),
  );
});

/// One point on a chart: the day, and the value for each series.
@immutable
class DayPoint {
  const DayPoint({
    required this.day,
    required this.steps,
    required this.waterMl,
    required this.habitsDone,
    required this.habitCount,
  });

  final DayKey day;
  final int steps;
  final int waterMl;
  final int habitsDone;
  final int habitCount;

  @override
  bool operator ==(Object other) =>
      other is DayPoint &&
      other.day == day &&
      other.steps == steps &&
      other.waterMl == waterMl &&
      other.habitsDone == habitsDone &&
      other.habitCount == habitCount;

  @override
  int get hashCode =>
      Object.hash(day, steps, waterMl, habitsDone, habitCount);
}

/// The chart series, one point per day in the range, oldest first, with
/// missing days filled in as zero.
///
/// This is the view model the brief's architecture rules ask for: the
/// screen needs a dense, ordered list and the repository returns a sparse
/// map, so the reshaping happens here rather than inside a `build`.
final rangePointsProvider = Provider<List<DayPoint>>((ref) {
  final logs = ref.watch(rangeLogsProvider).value ?? const <String, DailyLog>{};
  final range = ref.watch(statsRangeProvider);
  final today = ref.watch(todayProvider);
  final habits = ref.watch(habitsProvider).value ?? const [];

  final targets = <String, int>{
    for (final habit in habits) habit.id: habit.targetValue,
  };

  return <DayPoint>[
    for (var offset = range.days - 1; offset >= 0; offset--)
      _pointFor(
        day: today.addDays(-offset),
        logs: logs,
        targets: targets,
      ),
  ];
});

DayPoint _pointFor({
  required DayKey day,
  required Map<String, DailyLog> logs,
  required Map<String, int> targets,
}) {
  final log = logs[day.value] ?? DailyLog.empty(day);
  return DayPoint(
    day: day,
    steps: log.steps,
    waterMl: log.waterMl,
    habitsDone: StreakMath.habitsCompleted(log: log, targetsByHabitId: targets),
    habitCount: targets.length,
  );
}

/// Headline numbers above the chart. Derived so the three stat tiles do not
/// each recompute a sum in their own `build`.
@immutable
class RangeSummary {
  const RangeSummary({
    required this.totalSteps,
    required this.averageSteps,
    required this.bestDaySteps,
    required this.daysGoalMet,
    required this.totalWaterMl,
    required this.habitCompletionRate,
  });

  final int totalSteps;
  final int averageSteps;
  final int bestDaySteps;
  final int daysGoalMet;
  final int totalWaterMl;

  /// 0.0 - 1.0 across every (day x habit) slot in the range.
  final double habitCompletionRate;

  @override
  bool operator ==(Object other) =>
      other is RangeSummary &&
      other.totalSteps == totalSteps &&
      other.averageSteps == averageSteps &&
      other.bestDaySteps == bestDaySteps &&
      other.daysGoalMet == daysGoalMet &&
      other.totalWaterMl == totalWaterMl &&
      other.habitCompletionRate == habitCompletionRate;

  @override
  int get hashCode => Object.hash(
        totalSteps,
        averageSteps,
        bestDaySteps,
        daysGoalMet,
        totalWaterMl,
        habitCompletionRate,
      );
}

final rangeSummaryProvider = Provider<RangeSummary>((ref) {
  final points = ref.watch(rangePointsProvider);
  final goal = ref.watch(userProfileProvider).value?.stepGoal ??
      AppConfig.defaultStepGoal;

  if (points.isEmpty) {
    return const RangeSummary(
      totalSteps: 0,
      averageSteps: 0,
      bestDaySteps: 0,
      daysGoalMet: 0,
      totalWaterMl: 0,
      habitCompletionRate: 0,
    );
  }

  var totalSteps = 0;
  var bestDay = 0;
  var daysMet = 0;
  var totalWater = 0;
  var habitSlots = 0;
  var habitDone = 0;

  for (final point in points) {
    totalSteps += point.steps;
    if (point.steps > bestDay) bestDay = point.steps;
    if (goal > 0 && point.steps >= goal) daysMet++;
    totalWater += point.waterMl;
    habitSlots += point.habitCount;
    habitDone += point.habitsDone;
  }

  return RangeSummary(
    totalSteps: totalSteps,
    averageSteps: (totalSteps / points.length).round(),
    bestDaySteps: bestDay,
    daysGoalMet: daysMet,
    totalWaterMl: totalWater,
    habitCompletionRate: habitSlots == 0 ? 0 : habitDone / habitSlots,
  );
});
