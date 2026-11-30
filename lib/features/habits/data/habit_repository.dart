import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/request_guard.dart';
import '../../../core/error/result.dart';
import '../../../core/firebase/firebase_error_mapper.dart';
import '../../../core/firebase/firestore_refs.dart';
import '../../../core/time/day_key.dart';
import '../models/habit.dart';

/// Reads and writes `users/{uid}/habits` and the `habitProgress` map
/// denormalised onto `users/{uid}/dailyLogs/{day}`.
class HabitRepository {
  HabitRepository(this._refs);

  final FirestoreRefs _refs;

  /// Active habits, oldest first — a new one appears at the bottom of the
  /// list rather than reshuffling everything above it.
  ///
  /// Archived habits are excluded here but never deleted: their ticks stay
  /// in old `dailyLogs` documents, and a hard delete would leave those
  /// pointing at nothing.
  Stream<List<Habit>> watchActive(String uid) => _refs
          .habitCollection(uid)
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt')
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.toHabit()).toList())
          .handleError(_remap);

  /// Today's `{habitId: value}` progress map.
  Stream<Map<String, int>> watchProgress(String uid, DayKey day) => _refs
          .dailyLog(uid, day)
          .snapshots()
          .map((doc) {
            final raw = doc.data()?['habitProgress'] as Map<String, dynamic>?;
            if (raw == null) return const <String, int>{};
            return raw.map((key, value) => MapEntry(key, (value as num).toInt()));
          })
          .handleError(_remap);

  Future<Result<String>> create({
    required String uid,
    required String title,
    required String iconKey,
    required int colorValue,
    required int targetValue,
    required String unit,
    int? reminderHour,
    int? reminderMinute,
  }) =>
      guardRequest(() async {
        final ref = _refs.habitCollection(uid).doc();
        await ref.set(<String, dynamic>{
          'title': title,
          'iconKey': iconKey,
          'colorValue': colorValue,
          'targetValue': targetValue,
          'unit': unit,
          'frequency': 'daily',
          'isActive': true,
          if (reminderHour != null) 'reminderHour': reminderHour,
          if (reminderMinute != null) 'reminderMinute': reminderMinute,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return ref.id;
      });

  /// A merging write, like every other document in this app: a field this
  /// model does not know about yet must not be dropped by an edit.
  Future<Result<void>> update(String uid, Habit habit) => guardRequest(
        () => _refs.habit(uid, habit.id).set(
              <String, dynamic>{
                'title': habit.title,
                'iconKey': habit.iconKey,
                'colorValue': habit.colorValue,
                'targetValue': habit.targetValue,
                'unit': habit.unit,
                if (habit.hasReminder) ...{
                  'reminderHour': habit.reminderHour,
                  'reminderMinute': habit.reminderMinute,
                } else ...{
                  'reminderHour': FieldValue.delete(),
                  'reminderMinute': FieldValue.delete(),
                },
              },
              SetOptions(merge: true),
            ),
      );

  /// Soft delete: ticks already logged against this habit stay meaningful,
  /// and the id stays reserved so a stale reminder can still be cancelled.
  Future<Result<void>> archive(String uid, String habitId) => guardRequest(
        () => _refs.habit(uid, habitId).set(
              <String, dynamic>{
                'isActive': false,
                'archivedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            ),
      );

  /// Sets today's progress for one habit. Uses a dotted field path rather
  /// than a nested map so the write only touches this habit's entry —
  /// `SetOptions(merge: true)` with a nested map would still replace the
  /// whole `habitProgress` map, clobbering every other habit ticked today.
  Future<Result<void>> setProgress({
    required String uid,
    required DayKey day,
    required String habitId,
    required int value,
  }) =>
      guardRequest(
        () => _refs.dailyLog(uid, day).set(
              <String, dynamic>{
                'date': day.value,
                'habitProgress.$habitId': value,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            ),
      );

  Never _remap(Object error, StackTrace stack) => Error.throwWithStackTrace(
        error is FirebaseException ? FirebaseErrorMapper.fromFirebase(error) : error,
        stack,
      );
}

extension on QueryDocumentSnapshot<Json> {
  Habit toHabit() {
    final data = this.data();
    return Habit(
      id: id,
      title: data['title'] as String? ?? '',
      iconKey: data['iconKey'] as String? ?? 'checklist',
      colorValue: (data['colorValue'] as num?)?.toInt() ?? habitColorPalette.first.toARGB32(),
      targetValue: (data['targetValue'] as num?)?.toInt() ?? 1,
      unit: data['unit'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      reminderHour: (data['reminderHour'] as num?)?.toInt(),
      reminderMinute: (data['reminderMinute'] as num?)?.toInt(),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      archivedAt: (data['archivedAt'] as Timestamp?)?.toDate(),
    );
  }
}

final habitRepositoryProvider = Provider<HabitRepository>(
  (ref) => HabitRepository(ref.watch(firestoreRefsProvider)),
);
