import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/config/app_config.dart';
import '../../../core/prefs/local_prefs.dart';
import '../../../core/time/day_key.dart';
import '../../auth/auth.dart';
import '../../profile/application/user_profile_providers.dart';
import '../../profile/models/user_profile.dart';
import '../data/pedometer_service.dart';
import '../data/step_repository.dart';
import '../models/step_baseline_state.dart';
import '../models/step_flush_policy.dart';
import '../models/step_math.dart';
import '../models/step_reconciler.dart';
import '../models/steps_state.dart';

/// Drives the whole steps feature: permission, the sensor subscription, the
/// reboot/rollover-safe reconciliation, and the debounced Firestore flush.
///
/// App-wide and not auto-disposed, like `sessionProvider` — switching tabs
/// must not drop the sensor subscription or reset the flush debounce.
final stepTrackingControllerProvider =
    NotifierProvider<StepTrackingController, StepsState>(StepTrackingController.new);

class StepTrackingController extends Notifier<StepsState> {
  StreamSubscription<int>? _subscription;
  int _lastFlushedSteps = 0;
  DateTime _lastFlushAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  StepsState build() {
    final observer = _ResumeObserver(onResume: _start);
    WidgetsBinding.instance.addObserver(observer);
    ref.onDispose(() {
      WidgetsBinding.instance.removeObserver(observer);
      _subscription?.cancel();
    });
    unawaited(_start());
    return const StepsLoading();
  }

  /// Checks (and if needed requests) the activity-recognition permission,
  /// then subscribes to the sensor. Re-entrant and safe to call again, which
  /// is what the "grant permission" button and the app-resume hook both do.
  Future<void> _start() async {
    final status = await Permission.activityRecognition.status;
    if (status.isGranted) {
      _subscribe();
      return;
    }
    final result = await Permission.activityRecognition.request();
    if (result.isGranted) {
      _subscribe();
    } else if (result.isPermanentlyDenied) {
      state = const StepsPermissionRequired(isPermanent: true);
    } else {
      state = const StepsPermissionRequired();
    }
  }

  /// Called by the Profile tab's "allow" button after a permanent denial
  /// sends the user to system settings and they come back.
  Future<void> requestPermission() => _start();

  void _subscribe() {
    _subscription?.cancel();
    _subscription = ref.read(pedometerServiceProvider).rawStepStream().listen(
          _onReading,
          onError: (Object error) {
            state = const StepsUnavailable();
          },
        );
  }

  void _onReading(int raw) {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    final today = ref.read(todayProvider);
    final prefs = ref.read(localPrefsProvider);
    final baseline =
        prefs.stepBaseline ?? StepBaselineState.initial(dayKey: today.value, raw: raw);
    final reconciliation = StepReconciler.reconcile(state: baseline, raw: raw, today: today);
    unawaited(prefs.setStepBaseline(reconciliation.state));

    final profile = ref.read(userProfileProvider).value;
    state = StepsReady(
      todaySteps: reconciliation.todaySteps,
      distanceM: _distanceFor(reconciliation.todaySteps, profile),
      calories: _caloriesFor(reconciliation.todaySteps, profile),
      goal: profile?.stepGoal ?? AppConfig.defaultStepGoal,
    );

    if (reconciliation.rolledOver) {
      _flushDay(
        uid: uid,
        day: reconciliation.committedDay!,
        steps: reconciliation.committedSteps!,
        profile: profile,
      );
      _lastFlushedSteps = 0;
      _lastFlushAt = DateTime.now();
      return;
    }

    final now = DateTime.now();
    if (StepFlushPolicy.shouldFlush(
      lastFlushedSteps: _lastFlushedSteps,
      currentSteps: reconciliation.todaySteps,
      lastFlushAt: _lastFlushAt,
      now: now,
    )) {
      _flushDay(uid: uid, day: today, steps: reconciliation.todaySteps, profile: profile);
      _lastFlushedSteps = reconciliation.todaySteps;
      _lastFlushAt = now;
    }
  }

  void _flushDay({
    required String uid,
    required DayKey day,
    required int steps,
    required UserProfile? profile,
  }) {
    unawaited(ref.read(stepRepositoryProvider).flush(
          uid: uid,
          day: day,
          steps: steps,
          distanceM: _distanceFor(steps, profile),
          calories: _caloriesFor(steps, profile),
        ));
  }

  /// Direct manual entry for when [StepsUnavailable] — this phone has no
  /// step sensor. Bypasses the baseline entirely: there is nothing to
  /// reconcile, only a number to save.
  Future<void> submitManualSteps(int steps) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    final today = ref.read(todayProvider);
    final profile = ref.read(userProfileProvider).value;
    await ref.read(stepRepositoryProvider).flush(
          uid: uid,
          day: today,
          steps: steps,
          distanceM: _distanceFor(steps, profile),
          calories: _caloriesFor(steps, profile),
        );
    state = StepsReady(
      todaySteps: steps,
      distanceM: _distanceFor(steps, profile),
      calories: _caloriesFor(steps, profile),
      goal: profile?.stepGoal ?? AppConfig.defaultStepGoal,
    );
  }

  double _distanceFor(int steps, UserProfile? profile) =>
      StepMath.distanceMeters(steps, profile?.strideCm ?? AppConfig.fallbackStrideCm);

  double _caloriesFor(int steps, UserProfile? profile) => StepMath.calories(
        _distanceFor(steps, profile),
        profile?.weightKg ?? AppConfig.fallbackWeightKg,
      );
}

/// Re-reconciles on resume. `pedometer`'s stream delivers the sensor's
/// current cumulative value as soon as something subscribes, so tearing
/// down and resubscribing on resume is what makes "force-stop the app,
/// walk, reopen" (PHASES.md's Phase 3 "done when") work without a
/// foreground service.
class _ResumeObserver extends WidgetsBindingObserver {
  _ResumeObserver({required this.onResume});

  final Future<void> Function() onResume;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(onResume());
    }
  }
}
