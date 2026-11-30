import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../time/day_key.dart';
import 'firebase_providers.dart';

/// A raw Firestore document body. Repositories convert these into models.
typedef Json = Map<String, dynamic>;

/// Every Firestore path in the app, in one file.
///
/// Collection names are string literals exactly once, here. That matters for
/// two reasons: a typo in a path creates a new empty collection instead of
/// failing, and `firestore.rules` has to describe the same shape — when the
/// layout changes, these two files change together and nothing else does.
///
/// The layout uses subcollections under the user rather than five top-level
/// collections keyed by `uid`:
///
/// ```
/// users/{uid}
/// users/{uid}/habits/{habitId}
/// users/{uid}/dailyLogs/{yyyy-MM-dd}
/// users/{uid}/dailyLogs/{yyyy-MM-dd}/waterEntries/{entryId}
/// users/{uid}/achievements/{badgeId}      server-written only
/// users/{uid}/streaks/current             server-written only
/// ```
///
/// Security rules become three lines instead of twenty, and no query ever
/// needs a `where('uid', ...)` clause.
class FirestoreRefs {
  const FirestoreRefs(this._db);

  final FirebaseFirestore _db;

  static const String users = 'users';
  static const String habits = 'habits';
  static const String dailyLogs = 'dailyLogs';
  static const String waterEntries = 'waterEntries';
  static const String achievements = 'achievements';
  static const String streaks = 'streaks';

  /// There is one streak document per user and this is its ID. A fixed ID
  /// means the client can watch it without a query.
  static const String currentStreakId = 'current';

  CollectionReference<Json> get userCollection => _db.collection(users);

  DocumentReference<Json> user(String uid) => userCollection.doc(uid);

  CollectionReference<Json> habitCollection(String uid) =>
      user(uid).collection(habits);

  DocumentReference<Json> habit(String uid, String habitId) =>
      habitCollection(uid).doc(habitId);

  CollectionReference<Json> dailyLogCollection(String uid) =>
      user(uid).collection(dailyLogs);

  /// The day's log. The document ID is the [DayKey] string, which is what
  /// makes a write idempotent: logging water twice touches one document.
  DocumentReference<Json> dailyLog(String uid, DayKey day) =>
      dailyLogCollection(uid).doc(day.value);

  /// Individual water entries, so the user can undo one and see a history.
  /// The running total is denormalised onto the day document.
  CollectionReference<Json> waterEntryCollection(String uid, DayKey day) =>
      dailyLog(uid, day).collection(waterEntries);

  CollectionReference<Json> achievementCollection(String uid) =>
      user(uid).collection(achievements);

  /// Written only by the Express backend's cron job, never by the app, so a
  /// user cannot award themselves a streak. Enforced in `firestore.rules`.
  DocumentReference<Json> currentStreak(String uid) =>
      user(uid).collection(streaks).doc(currentStreakId);
}

final firestoreRefsProvider = Provider<FirestoreRefs>(
  (ref) => FirestoreRefs(ref.watch(firebaseFirestoreProvider)),
);
