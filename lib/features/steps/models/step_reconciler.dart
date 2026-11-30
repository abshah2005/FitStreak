import 'package:flutter/foundation.dart';

import '../../../core/time/day_key.dart';
import 'step_baseline_state.dart';

/// The result of feeding one sensor reading through [StepReconciler].
@immutable
final class StepReconciliation {
  const StepReconciliation({
    required this.state,
    required this.todaySteps,
    this.committedDay,
    this.committedSteps,
  });

  /// The new baseline to persist.
  final StepBaselineState state;

  /// Steps counted so far on [state.dayKey].
  final int todaySteps;

  /// Set only when this reading crossed a midnight boundary: the day that
  /// just finished, with its final total, ready to flush to Firestore
  /// immediately rather than waiting for the debounce window.
  final DayKey? committedDay;
  final int? committedSteps;

  bool get rolledOver => committedDay != null;
}

/// Turns `TYPE_STEP_COUNTER` readings (cumulative since last boot) into a
/// per-day step count that survives both a midnight rollover and a device
/// reboot, per PHASES.md's §Step algorithm.
///
/// Pure and stateless: every call takes the previous [StepBaselineState] and
/// returns a new one, so it needs no sensor, no clock and no storage to
/// test.
abstract final class StepReconciler {
  static StepReconciliation reconcile({
    required StepBaselineState state,
    required int raw,
    required DayKey today,
  }) {
    var dayKey = state.dayKey;
    var anchor = state.anchor;
    var accumulated = state.accumulated;
    final lastRaw = state.lastRaw;

    DayKey? committedDay;
    int? committedSteps;

    if (dayKey != today.value) {
      committedDay = DayKey.parse(dayKey);
      committedSteps = accumulated + (lastRaw - anchor);
      dayKey = today.value;
      accumulated = 0;
      anchor = raw;
    }

    if (raw < lastRaw) {
      // The counter restarted at zero: a reboot happened since the last
      // reading. Bank what had accumulated since the anchor and start a
      // fresh anchor at zero, since that is where the sensor now is.
      accumulated += lastRaw - anchor;
      anchor = 0;
    }

    final todaySteps = accumulated + (raw - anchor);

    return StepReconciliation(
      state: StepBaselineState(
        dayKey: dayKey,
        anchor: anchor,
        accumulated: accumulated,
        lastRaw: raw,
      ),
      todaySteps: todaySteps,
      committedDay: committedDay,
      committedSteps: committedSteps,
    );
  }
}
