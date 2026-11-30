import '../../../core/config/app_config.dart';

/// Whether the current step count is worth writing to Firestore yet.
///
/// The sensor can fire many times a second; writing every reading would
/// blow the Firestore free-tier write quota (PHASES.md, risk #1). So a
/// flush happens on whichever comes first: [AppConfig.stepFlushDelta] more
/// steps than the last flush, or [AppConfig.stepFlushInterval] since it.
///
/// Pure so the debounce window can be tested without a timer or Firestore.
abstract final class StepFlushPolicy {
  static bool shouldFlush({
    required int lastFlushedSteps,
    required int currentSteps,
    required DateTime lastFlushAt,
    required DateTime now,
  }) {
    final stepsSinceFlush = currentSteps - lastFlushedSteps;
    if (stepsSinceFlush >= AppConfig.stepFlushDelta) return true;
    return now.difference(lastFlushAt) >= AppConfig.stepFlushInterval;
  }
}
