import 'package:flutter/foundation.dart';

/// Water interval reminders, stored on `users/{uid}.reminderSettings`.
///
/// Per-habit reminder times live on each habit document instead — they are
/// naturally one-per-habit, while the water reminder is one setting for the
/// whole day, so it belongs on the profile.
@immutable
final class ReminderSettings {
  const ReminderSettings({
    this.waterRemindersEnabled = false,
    this.waterIntervalMinutes = 120,
    this.waterStartHour = 8,
    this.waterEndHour = 22,
  });

  final bool waterRemindersEnabled;
  final int waterIntervalMinutes;
  final int waterStartHour;
  final int waterEndHour;

  ReminderSettings copyWith({
    bool? waterRemindersEnabled,
    int? waterIntervalMinutes,
    int? waterStartHour,
    int? waterEndHour,
  }) =>
      ReminderSettings(
        waterRemindersEnabled: waterRemindersEnabled ?? this.waterRemindersEnabled,
        waterIntervalMinutes: waterIntervalMinutes ?? this.waterIntervalMinutes,
        waterStartHour: waterStartHour ?? this.waterStartHour,
        waterEndHour: waterEndHour ?? this.waterEndHour,
      );

  @override
  bool operator ==(Object other) =>
      other is ReminderSettings &&
      other.waterRemindersEnabled == waterRemindersEnabled &&
      other.waterIntervalMinutes == waterIntervalMinutes &&
      other.waterStartHour == waterStartHour &&
      other.waterEndHour == waterEndHour;

  @override
  int get hashCode =>
      Object.hash(waterRemindersEnabled, waterIntervalMinutes, waterStartHour, waterEndHour);
}
