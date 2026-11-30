import 'package:flutter/foundation.dart';

/// The four values the reboot/rollover-safe step algorithm needs, persisted
/// on-device because they are tied to *this phone's* boot counter — see
/// `core/prefs/local_prefs.dart`.
@immutable
final class StepBaselineState {
  const StepBaselineState({
    required this.dayKey,
    required this.anchor,
    required this.accumulated,
    required this.lastRaw,
  });

  factory StepBaselineState.initial({required String dayKey, required int raw}) =>
      StepBaselineState(dayKey: dayKey, anchor: raw, accumulated: 0, lastRaw: raw);

  /// `DayKey.value` these readings belong to.
  final String dayKey;

  /// Sensor value at the start of [dayKey].
  final int anchor;

  /// Steps already banked today, from before a reboot reset the sensor.
  final int accumulated;

  /// Previous sensor reading, used to detect a reboot (`raw < lastRaw`).
  final int lastRaw;

  StepBaselineState copyWith({
    String? dayKey,
    int? anchor,
    int? accumulated,
    int? lastRaw,
  }) =>
      StepBaselineState(
        dayKey: dayKey ?? this.dayKey,
        anchor: anchor ?? this.anchor,
        accumulated: accumulated ?? this.accumulated,
        lastRaw: lastRaw ?? this.lastRaw,
      );

  @override
  bool operator ==(Object other) =>
      other is StepBaselineState &&
      other.dayKey == dayKey &&
      other.anchor == anchor &&
      other.accumulated == accumulated &&
      other.lastRaw == lastRaw;

  @override
  int get hashCode => Object.hash(dayKey, anchor, accumulated, lastRaw);

  @override
  String toString() =>
      'StepBaselineState(dayKey: $dayKey, anchor: $anchor, accumulated: $accumulated, lastRaw: $lastRaw)';
}
