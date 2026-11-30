import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/result.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/time/day_key.dart';
import '../../auth/auth.dart';
import '../data/habit_repository.dart';
import '../models/habit.dart';

/// The signed-in user's active habits, live.
final habitsProvider = StreamProvider<List<Habit>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  if (uid == null) return Stream.value(const <Habit>[]);
  return ref.watch(habitRepositoryProvider).watchActive(uid);
});

/// Today's `{habitId: value}` progress.
final habitProgressProvider = StreamProvider<Map<String, int>>((ref) {
  final uid = ref.watch(currentUserProvider)?.uid;
  final day = ref.watch(todayProvider);
  if (uid == null) return Stream.value(const <String, int>{});
  return ref.watch(habitRepositoryProvider).watchProgress(uid, day);
});

/// Ticking a habit up or down. No local state of its own — [habitsProvider]
/// and [habitProgressProvider] are the only sources of truth — so this is a
/// plain class of methods rather than a `Notifier`. Firestore's offline
/// cache absorbs the common failure mode (no connection), so there is no
/// error state to show for a single tap, the same reasoning that makes the
/// steps feature's flush "fire and forget".
class HabitProgressController {
  HabitProgressController(this.ref);

  final Ref ref;

  Future<void> increment(Habit habit, int currentValue) =>
      _set(habit, (currentValue + 1).clamp(0, habit.targetValue * 10));

  Future<void> decrement(Habit habit, int currentValue) =>
      _set(habit, (currentValue - 1).clamp(0, habit.targetValue * 10));

  Future<void> _set(Habit habit, int value) async {
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;
    await ref.read(habitRepositoryProvider).setProgress(
          uid: uid,
          day: ref.read(todayProvider),
          habitId: habit.id,
          value: value,
        );
  }
}

final habitProgressControllerProvider = Provider(HabitProgressController.new);

@immutable
class HabitFormState {
  const HabitFormState({this.isSubmitting = false, this.error, this.savedAt});

  final bool isSubmitting;
  final AppException? error;

  /// Bumped on every successful save, archive or create — the form and the
  /// list screen both watch this to know when to pop or stop a spinner.
  final DateTime? savedAt;

  @override
  bool operator ==(Object other) =>
      other is HabitFormState &&
      other.isSubmitting == isSubmitting &&
      other.error == error &&
      other.savedAt == savedAt;

  @override
  int get hashCode => Object.hash(isSubmitting, error, savedAt);
}

/// Creates, edits and archives habits, and keeps each one's reminder in
/// sync with its stored time. Scheduling and cancelling a
/// `NotificationService` alarm happens outside Firestore, so every write
/// that changes a reminder has to follow through with the matching
/// schedule call or the two fall out of sync.
class HabitFormController extends Notifier<HabitFormState> {
  @override
  HabitFormState build() => const HabitFormState();

  void clearError() {
    if (state.error != null) state = const HabitFormState();
  }

  Future<void> create({
    required String title,
    required String iconKey,
    required int colorValue,
    required int targetValue,
    required String unit,
    int? reminderHour,
    int? reminderMinute,
  }) async {
    if (state.isSubmitting) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    state = const HabitFormState(isSubmitting: true);
    final result = await ref.read(habitRepositoryProvider).create(
          uid: uid,
          title: title,
          iconKey: iconKey,
          colorValue: colorValue,
          targetValue: targetValue,
          unit: unit,
          reminderHour: reminderHour,
          reminderMinute: reminderMinute,
        );
    if (!ref.mounted) return;

    switch (result) {
      case Success(data: final habitId):
        if (reminderHour != null && reminderMinute != null) {
          await _scheduleReminder(habitId, title, reminderHour, reminderMinute);
        }
        if (!ref.mounted) return;
        state = HabitFormState(savedAt: DateTime.now());
      case Failure(:final error):
        state = HabitFormState(error: error);
    }
  }

  Future<void> update(Habit habit) async {
    if (state.isSubmitting) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    state = const HabitFormState(isSubmitting: true);
    final result = await ref.read(habitRepositoryProvider).update(uid, habit);
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        final notifications = ref.read(notificationServiceProvider);
        if (habit.hasReminder) {
          await _scheduleReminder(
            habit.id,
            habit.title,
            habit.reminderHour!,
            habit.reminderMinute!,
          );
        } else {
          await notifications.cancelHabitReminder(habit.id);
        }
        if (!ref.mounted) return;
        state = HabitFormState(savedAt: DateTime.now());
      case Failure(:final error):
        state = HabitFormState(error: error);
    }
  }

  Future<void> archive(Habit habit) async {
    if (state.isSubmitting) return;
    final uid = ref.read(currentUserProvider)?.uid;
    if (uid == null) return;

    state = const HabitFormState(isSubmitting: true);
    final result = await ref.read(habitRepositoryProvider).archive(uid, habit.id);
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        await ref.read(notificationServiceProvider).cancelHabitReminder(habit.id);
        if (!ref.mounted) return;
        state = HabitFormState(savedAt: DateTime.now());
      case Failure(:final error):
        state = HabitFormState(error: error);
    }
  }

  /// Requests the notification permission on first use rather than at app
  /// launch — the user sees the system prompt right after asking for a
  /// reminder, when the reason for it is obvious.
  Future<void> _scheduleReminder(
    String habitId,
    String title,
    int hour,
    int minute,
  ) async {
    final notifications = ref.read(notificationServiceProvider);
    final granted = await notifications.requestPermission();
    if (!granted) return;
    await notifications.scheduleHabitReminder(
      habitId: habitId,
      hour: hour,
      minute: minute,
      habitTitle: title,
    );
  }
}

final habitFormControllerProvider =
    NotifierProvider<HabitFormController, HabitFormState>(
  HabitFormController.new,
  isAutoDispose: true,
);
