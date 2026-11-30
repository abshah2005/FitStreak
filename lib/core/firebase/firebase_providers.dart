import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Firebase SDK singletons, behind providers so tests can replace them.
///
/// Nothing outside `core/firebase/` and a feature's `data/` layer should
/// touch these. ViewModels talk to repositories; repositories talk to these.
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firebaseFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

/// The single source of truth for "is someone signed in".
///
/// Firebase persists the session itself and refreshes tokens in the
/// background, so restoring a session on launch is just the first value this
/// stream emits. There is no stored-token dance to write.
///
/// Emits `null` when signed out, and a [User] when signed in.
final authStateChangesProvider = StreamProvider<User?>(
  (ref) => ref.watch(firebaseAuthProvider).authStateChanges(),
);
