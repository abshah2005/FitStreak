import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;

/// Schedules water-interval and per-habit reminders.
///
/// Every reminder uses `AndroidScheduleMode.inexactAllowWhileIdle`: exact
/// alarms need `USE_EXACT_ALARM`, which Google Play restricts to alarm and
/// calendar apps, and a reminder landing ten minutes late is invisible to
/// the user (see PHASES.md decision 4).
///
/// Rescheduling after a reboot or an app update is handled by the plugin's
/// own Android receivers, already declared in `AndroidManifest.xml` back in
/// Phase 1 — this class only has to schedule once, not re-arm itself.
class NotificationService {
  NotificationService(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  static const String _channelId = 'reminders';
  static const String _channelName = 'Reminders';

  /// IDs are partitioned by range so a water slot and a habit reminder can
  /// never collide: water occupies `[1, _maxWaterSlots]`, habits are offset
  /// well clear of that.
  static const int _waterSlotBase = 1;
  static const int _maxWaterSlots = 48; // every 30 min across a full day
  static const int _habitIdOffset = 10000;

  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: 'Water and habit reminders',
          ),
        );
  }

  /// Android 13+ requires this at runtime; earlier versions grant it at
  /// install time and `permission_handler` reports those as already
  /// granted. Mirrors the activity-recognition flow in the steps feature:
  /// ask only when the user turns a reminder on, not on app launch.
  Future<bool> requestPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> scheduleHabitReminder({
    required String habitId,
    required int hour,
    required int minute,
    required String habitTitle,
  }) =>
      _plugin.zonedSchedule(
        id: _habitNotificationId(habitId),
        scheduledDate: _nextInstanceOf(hour, minute),
        title: habitTitle,
        body: 'Time to tick this off today.',
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );

  Future<void> cancelHabitReminder(String habitId) =>
      _plugin.cancel(id: _habitNotificationId(habitId));

  /// One notification per interval slot between [startHour] and [endHour],
  /// each repeating daily. `zonedSchedule` has no "every N minutes" mode,
  /// so the window is split into fixed slots up front instead, and the old
  /// set of slots is cancelled first in case the interval shrank.
  Future<void> scheduleWaterReminders({
    required int intervalMinutes,
    required int startHour,
    required int endHour,
  }) async {
    await cancelWaterReminders();
    final slots = waterSlots(
      intervalMinutes: intervalMinutes,
      startHour: startHour,
      endHour: endHour,
    );
    for (var i = 0; i < slots.length; i++) {
      final (hour, minute) = slots[i];
      await _plugin.zonedSchedule(
        id: _waterSlotBase + i,
        scheduledDate: _nextInstanceOf(hour, minute),
        title: 'Stay hydrated',
        body: 'Time for a glass of water.',
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelWaterReminders() async {
    for (var i = 0; i < _maxWaterSlots; i++) {
      await _plugin.cancel(id: _waterSlotBase + i);
    }
  }

  /// The `(hour, minute)` of each reminder a water schedule produces.
  ///
  /// A pure function so the slot maths — where the window starts, how it
  /// steps, where it stops — is unit-testable without the plugin.
  @visibleForTesting
  static List<(int, int)> waterSlots({
    required int intervalMinutes,
    required int startHour,
    required int endHour,
  }) {
    assert(intervalMinutes > 0, 'water reminder interval must be positive');
    final startMinutes = startHour * 60;
    final endMinutes = endHour * 60;
    final slots = <(int, int)>[];
    for (
      var m = startMinutes;
      m <= endMinutes && slots.length < _maxWaterSlots;
      m += intervalMinutes
    ) {
      slots.add((m ~/ 60, m % 60));
    }
    return slots;
  }

  /// A stable ID derived from the Firestore document ID, offset clear of
  /// the water reminder range so the two ID spaces can never collide.
  static int _habitNotificationId(String habitId) =>
      _habitIdOffset + (habitId.hashCode & 0x7FFFFFFF) % 100000;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(_channelId, _channelName),
  );

  /// The next occurrence of [hour]:[minute] in local time — today if it has
  /// not passed yet, otherwise tomorrow. `zonedSchedule` requires a future
  /// date even for a daily-repeating reminder; after the first fire,
  /// `matchDateTimeComponents` takes over.
  static tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(FlutterLocalNotificationsPlugin()),
);
