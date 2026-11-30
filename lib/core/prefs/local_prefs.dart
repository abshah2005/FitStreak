import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/steps/models/step_baseline_state.dart';

/// Loaded once in `main()` and injected here, so everything downstream can
/// read preferences synchronously instead of awaiting on every screen.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw StateError(
    'sharedPreferencesProvider must be overridden in main(). '
    'See lib/main.dart.',
  ),
);

/// Small, non-sensitive, device-local values.
///
/// This is deliberately **not** where app data lives. Habits, logs and goals
/// belong in Firestore so they survive a new phone. What belongs here is
/// state that would be meaningless on another device:
///
///   - the pedometer's baseline reading (Phase 3), which is tied to this
///     device's boot counter and worthless anywhere else
///   - which theme the user picked
class LocalPrefs {
  const LocalPrefs(this._prefs);

  final SharedPreferences _prefs;

  static const String _themeModeKey = 'theme_mode';
  static const String _stepDayKey = 'step_baseline_day';
  static const String _stepAnchorKey = 'step_baseline_anchor';
  static const String _stepAccumulatedKey = 'step_baseline_accumulated';
  static const String _stepLastRawKey = 'step_baseline_last_raw';

  ThemeMode get themeMode => switch (_prefs.getString(_themeModeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  Future<void> setThemeMode(ThemeMode mode) => _prefs.setString(
        _themeModeKey,
        switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
      );

  /// The pedometer reconciliation baseline (Phase 3), or null before the
  /// first-ever sensor reading on this device. Tied to this phone's boot
  /// counter, which is why it lives here and not in Firestore.
  StepBaselineState? get stepBaseline {
    final dayKey = _prefs.getString(_stepDayKey);
    final anchor = _prefs.getInt(_stepAnchorKey);
    final accumulated = _prefs.getInt(_stepAccumulatedKey);
    final lastRaw = _prefs.getInt(_stepLastRawKey);
    if (dayKey == null || anchor == null || accumulated == null || lastRaw == null) {
      return null;
    }
    return StepBaselineState(
      dayKey: dayKey,
      anchor: anchor,
      accumulated: accumulated,
      lastRaw: lastRaw,
    );
  }

  Future<void> setStepBaseline(StepBaselineState state) => Future.wait([
        _prefs.setString(_stepDayKey, state.dayKey),
        _prefs.setInt(_stepAnchorKey, state.anchor),
        _prefs.setInt(_stepAccumulatedKey, state.accumulated),
        _prefs.setInt(_stepLastRawKey, state.lastRaw),
      ]);
}

final localPrefsProvider = Provider<LocalPrefs>(
  (ref) => LocalPrefs(ref.watch(sharedPreferencesProvider)),
);

/// Light / dark / follow-system, remembered across launches.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(localPrefsProvider).themeMode;

  Future<void> set(ThemeMode mode) async {
    if (mode == state) return;
    state = mode;
    await ref.read(localPrefsProvider).setThemeMode(mode);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
