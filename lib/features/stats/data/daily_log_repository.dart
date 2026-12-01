import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_error_mapper.dart';
import '../../../core/firebase/firestore_refs.dart';
import '../../../core/time/day_key.dart';
import '../models/daily_log.dart';

/// Reads a range of `users/{uid}/dailyLogs` documents.
///
/// A new, read-only repository rather than a method added to the steps,
/// water or habits repositories: those three each own one slice of the day
/// document and write it, and the Progress screen needs all three slices
/// and writes none of them.
///
/// The range is expressed over the **document ID**, not a `date` field,
/// because the ID *is* the `yyyy-MM-dd` key and sorts chronologically. That
/// means no composite index to deploy and no dependence on every writer
/// remembering to set `date`.
class DailyLogRepository {
  DailyLogRepository(this._refs);

  final FirestoreRefs _refs;

  /// Every log from [from] to [to] inclusive, keyed by `DayKey.value`.
  ///
  /// Days with no document are simply absent from the map; callers fill
  /// them with [DailyLog.empty] so a chart has a point per day.
  Stream<Map<String, DailyLog>> watchRange({
    required String uid,
    required DayKey from,
    required DayKey to,
  }) =>
      _refs
          .dailyLogCollection(uid)
          .orderBy(FieldPath.documentId)
          .startAt(<Object>[from.value])
          .endAt(<Object>[to.value])
          .snapshots()
          .map(_toMap)
          .handleError(_remap);

  static Map<String, DailyLog> _toMap(QuerySnapshot<Json> snapshot) {
    final result = <String, DailyLog>{};
    for (final doc in snapshot.docs) {
      final log = doc.toDailyLog();
      // A document whose ID is not a valid day key is skipped rather than
      // thrown on: one corrupt ID should not blank the whole chart.
      if (log != null) result[log.day.value] = log;
    }
    return result;
  }

  Never _remap(Object error, StackTrace stack) => Error.throwWithStackTrace(
        error is FirebaseException
            ? FirebaseErrorMapper.fromFirebase(error)
            : error,
        stack,
      );
}

extension on QueryDocumentSnapshot<Json> {
  DailyLog? toDailyLog() {
    final DayKey day;
    try {
      day = DayKey.parse(id);
    } on FormatException {
      return null;
    }

    final data = this.data();
    final rawProgress = data['habitProgress'] as Map<String, dynamic>?;

    return DailyLog(
      day: day,
      steps: (data['steps'] as num?)?.toInt() ?? 0,
      waterMl: (data['waterMl'] as num?)?.toInt() ?? 0,
      distanceM: (data['distanceM'] as num?)?.toDouble() ?? 0,
      calories: (data['calories'] as num?)?.toDouble() ?? 0,
      habitProgress: rawProgress == null
          ? const <String, int>{}
          : rawProgress.map(
              (key, value) => MapEntry(key, (value as num).toInt()),
            ),
    );
  }
}

final dailyLogRepositoryProvider = Provider<DailyLogRepository>(
  (ref) => DailyLogRepository(ref.watch(firestoreRefsProvider)),
);
