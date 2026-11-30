import 'package:fitstreak/core/time/day_key.dart';
import 'package:fitstreak/features/steps/models/step_baseline_state.dart';
import 'package:fitstreak/features/steps/models/step_reconciler.dart';
import 'package:flutter_test/flutter_test.dart';

/// Implements PHASES.md's §Step algorithm pseudocode. Pure, so every case
/// below needs no sensor, no clock and no storage — just the four baseline
/// values and a reading.
void main() {
  final today = DayKey.parse('2026-03-07');

  group('normal walking', () {
    test('first-ever reading becomes the anchor with zero steps', () {
      final state = StepBaselineState.initial(dayKey: today.value, raw: 5000);
      final result = StepReconciler.reconcile(state: state, raw: 5000, today: today);
      expect(result.todaySteps, 0);
      expect(result.rolledOver, isFalse);
    });

    test('steps rise with the raw counter', () {
      final state = StepBaselineState(dayKey: today.value, anchor: 5000, accumulated: 0, lastRaw: 5000);
      final result = StepReconciler.reconcile(state: state, raw: 5120, today: today);
      expect(result.todaySteps, 120);
      expect(result.state.lastRaw, 5120);
    });
  });

  group('midnight rollover', () {
    test('commits yesterday and starts a fresh anchor for today', () {
      final yesterday = today.previous;
      final state = StepBaselineState(
        dayKey: yesterday.value,
        anchor: 1000,
        accumulated: 0,
        lastRaw: 9500,
      );
      final result = StepReconciler.reconcile(state: state, raw: 9510, today: today);

      expect(result.rolledOver, isTrue);
      expect(result.committedDay, yesterday);
      expect(result.committedSteps, 8500);
      expect(result.state.dayKey, today.value);
      expect(result.state.anchor, 9510);
      expect(result.todaySteps, 0);
    });

    test('second reading on the new day counts from the new anchor', () {
      final state = StepBaselineState(dayKey: today.value, anchor: 9510, accumulated: 0, lastRaw: 9510);
      final result = StepReconciler.reconcile(state: state, raw: 9530, today: today);
      expect(result.rolledOver, isFalse);
      expect(result.todaySteps, 20);
    });
  });

  group('reboot (sensor restarts at zero)', () {
    test('banks accumulated steps and resumes counting from zero', () {
      final state = StepBaselineState(dayKey: today.value, anchor: 5000, accumulated: 0, lastRaw: 5300);
      // Reboot happened: the new raw value is less than the last one seen.
      final result = StepReconciler.reconcile(state: state, raw: 40, today: today);

      expect(result.rolledOver, isFalse);
      expect(result.state.anchor, 0);
      expect(result.state.accumulated, 300); // banked: lastRaw(5300) - anchor(5000)
      expect(result.todaySteps, 340); // accumulated(300) + (raw(40) - anchor(0))
    });

    test('further steps after a reboot keep accumulating correctly', () {
      final afterReboot = StepBaselineState(dayKey: today.value, anchor: 0, accumulated: 300, lastRaw: 40);
      final result = StepReconciler.reconcile(state: afterReboot, raw: 100, today: today);
      expect(result.todaySteps, 400);
    });
  });
}
