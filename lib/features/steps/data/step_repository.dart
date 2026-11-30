import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/request_guard.dart';
import '../../../core/error/result.dart';
import '../../../core/firebase/firestore_refs.dart';
import '../../../core/time/day_key.dart';

/// Writes step aggregates into `users/{uid}/dailyLogs/{day}`.
///
/// This is the one place the steps feature touches Firestore. It never
/// reads the document back — [StepTrackingController] is the source of
/// truth for "today's steps" while the app is open, rebuilt from the local
/// baseline, not from a round-trip.
class StepRepository {
  StepRepository(this._refs);

  final FirestoreRefs _refs;

  /// Merges `steps`, `distanceM` and `calories` into [day]'s log. Merging
  /// matters here just as it does for the profile document: water and habit
  /// writes (later phases) touch the same document and must not be
  /// clobbered by a steps-only write.
  Future<Result<void>> flush({
    required String uid,
    required DayKey day,
    required int steps,
    required double distanceM,
    required double calories,
  }) =>
      guardRequest(
        () => _refs.dailyLog(uid, day).set(
              <String, dynamic>{
                'date': day.value,
                'steps': steps,
                'distanceM': distanceM,
                'calories': calories,
                'updatedAt': FieldValue.serverTimestamp(),
              },
              SetOptions(merge: true),
            ),
      );
}

final stepRepositoryProvider = Provider<StepRepository>(
  (ref) => StepRepository(ref.watch(firestoreRefsProvider)),
);
