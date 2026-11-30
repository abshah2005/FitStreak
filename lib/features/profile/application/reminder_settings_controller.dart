import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../../core/notifications/notification_service.dart';
import '../data/profile_repository.dart';
import '../models/reminder_settings.dart';
import '../models/user_profile.dart';

/// Saves water reminder settings and keeps the scheduled notifications in
/// sync with them — the same "write, then follow through with the matching
/// schedule call" rule `HabitFormController` applies to per-habit reminders.
class ReminderSettingsController {
  ReminderSettingsController(this.ref);

  final Ref ref;

  Future<void> update(UserProfile profile, ReminderSettings settings) async {
    final result = await ref
        .read(profileRepositoryProvider)
        .save(profile.copyWith(reminderSettings: settings));
    if (result is Failure) return;

    final notifications = ref.read(notificationServiceProvider);
    if (!settings.waterRemindersEnabled) {
      await notifications.cancelWaterReminders();
      return;
    }

    final granted = await notifications.requestPermission();
    if (!granted) return;
    await notifications.scheduleWaterReminders(
      intervalMinutes: settings.waterIntervalMinutes,
      startHour: settings.waterStartHour,
      endHour: settings.waterEndHour,
    );
  }
}

final reminderSettingsControllerProvider = Provider(ReminderSettingsController.new);
