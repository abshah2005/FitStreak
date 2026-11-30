import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/request_guard.dart';
import '../../../core/error/result.dart';
import '../../../core/firebase/firebase_error_mapper.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../../core/firebase/firestore_refs.dart';
import '../../../core/time/day_key.dart';
import '../models/water_entry.dart';

/// Reads and writes `users/{uid}/dailyLogs/{day}/waterEntries`, and the
/// `waterMl` total denormalised onto the day document itself.
///
/// The entry and the total are written together, in one batch, so the two
/// numbers — "what you logged" and "today's total" — can never drift apart
/// even if the app is killed mid-write: a batch either lands whole or not
/// at all.
class WaterRepository {
  WaterRepository(this._db, this._refs);

  final FirebaseFirestore _db;
  final FirestoreRefs _refs;

  /// Today's entries, newest first — what the history list and undo need.
  Stream<List<WaterEntry>> watchEntries(String uid, DayKey day) => _refs
          .waterEntryCollection(uid, day)
          .orderBy('loggedAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) => doc.toEntry()).toList())
          .handleError(_remap);

  /// The running total, so the ring doesn't have to sum every entry on
  /// every rebuild.
  Stream<int> watchTotalMl(String uid, DayKey day) => _refs
          .dailyLog(uid, day)
          .snapshots()
          .map((doc) => (doc.data()?['waterMl'] as num?)?.toInt() ?? 0)
          .handleError(_remap);

  Future<Result<void>> logCup({
    required String uid,
    required DayKey day,
    required int amountMl,
  }) =>
      guardRequest(() async {
        final batch = _db.batch();
        batch.set(_refs.waterEntryCollection(uid, day).doc(), <String, dynamic>{
          'amountMl': amountMl,
          'loggedAt': FieldValue.serverTimestamp(),
        });
        batch.set(
          _refs.dailyLog(uid, day),
          <String, dynamic>{
            'date': day.value,
            'waterMl': FieldValue.increment(amountMl),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        await batch.commit();
      });

  /// Deletes [entryId] and reverses its amount from the day total.
  ///
  /// [amountMl] comes from the entry being undone rather than a fresh read,
  /// so undo works offline from whatever the UI already has cached.
  Future<Result<void>> undoEntry({
    required String uid,
    required DayKey day,
    required String entryId,
    required int amountMl,
  }) =>
      guardRequest(() async {
        final batch = _db.batch();
        batch.delete(_refs.waterEntryCollection(uid, day).doc(entryId));
        batch.set(
          _refs.dailyLog(uid, day),
          <String, dynamic>{
            'waterMl': FieldValue.increment(-amountMl),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
        await batch.commit();
      });

  // Streams bypass guardRequest, so Firestore errors are remapped here —
  // otherwise a raw FirebaseException reaches the UI as a gRPC status code.
  Never _remap(Object error, StackTrace stack) => Error.throwWithStackTrace(
        error is FirebaseException ? FirebaseErrorMapper.fromFirebase(error) : error,
        stack,
      );
}

extension on QueryDocumentSnapshot<Json> {
  WaterEntry toEntry() {
    final data = this.data();
    final loggedAt = data['loggedAt'];
    return WaterEntry(
      id: id,
      amountMl: (data['amountMl'] as num).toInt(),
      // A write's own server timestamp reads back null until the server
      // round-trip completes; fall back to "now" so a just-logged entry
      // still has a time to show instead of throwing.
      loggedAt: loggedAt is Timestamp ? loggedAt.toDate() : DateTime.now(),
    );
  }
}

final waterRepositoryProvider = Provider<WaterRepository>(
  (ref) => WaterRepository(
    ref.watch(firebaseFirestoreProvider),
    ref.watch(firestoreRefsProvider),
  ),
);
