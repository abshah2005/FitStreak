import 'package:fitstreak/features/steps/models/step_flush_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 3, 7, 12, 0, 0);

  test('flushes once the step delta threshold is crossed', () {
    final shouldFlush = StepFlushPolicy.shouldFlush(
      lastFlushedSteps: 1000,
      currentSteps: 1050, // AppConfig.stepFlushDelta == 50
      lastFlushAt: now,
      now: now,
    );
    expect(shouldFlush, isTrue);
  });

  test('flushes once the time interval has elapsed, regardless of delta', () {
    final shouldFlush = StepFlushPolicy.shouldFlush(
      lastFlushedSteps: 1000,
      currentSteps: 1001,
      lastFlushAt: now.subtract(const Duration(minutes: 1)), // AppConfig.stepFlushInterval
      now: now,
    );
    expect(shouldFlush, isTrue);
  });

  test('does not flush when neither threshold is met', () {
    final shouldFlush = StepFlushPolicy.shouldFlush(
      lastFlushedSteps: 1000,
      currentSteps: 1010,
      lastFlushAt: now.subtract(const Duration(seconds: 10)),
      now: now,
    );
    expect(shouldFlush, isFalse);
  });
}
