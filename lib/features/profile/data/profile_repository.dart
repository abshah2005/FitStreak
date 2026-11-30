import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/request_guard.dart';
import '../../../core/error/result.dart';
import '../../../core/firebase/firebase_error_mapper.dart';
import '../../../core/firebase/firestore_refs.dart';
import '../models/user_profile.dart';
import 'dto/user_profile_dto.dart';
import 'mappers/user_profile_mapper.dart';

/// Reads and writes `users/{uid}`.
class ProfileRepository {
  ProfileRepository(this._refs);

  final FirestoreRefs _refs;

  /// The live profile document, or null when it does not exist yet.
  ///
  /// Null is a real state, not an error: a brand-new account has an auth
  /// identity but no profile document until onboarding writes one. The
  /// router uses exactly that to decide whether to show onboarding.
  ///
  /// A stream rather than a one-off read so an edited goal shows up
  /// everywhere at once, and so Firestore's offline cache can serve it.
  Stream<UserProfile?> watch(String uid) => _refs
          .user(uid)
          .snapshots()
          .map((doc) => doc.exists ? doc.toProfile() : null)
          .handleError((Object error, StackTrace stack) {
        // Streams bypass guardRequest, so map Firestore errors here instead;
        // otherwise a raw FirebaseException reaches ErrorView and the user
        // sees a gRPC status code.
        Error.throwWithStackTrace(
          error is FirebaseException
              ? FirebaseErrorMapper.fromFirebase(error)
              : error,
          stack,
        );
      });

  /// Creates or updates the document with a merging write.
  ///
  /// Merging matters: later phases add fields to this document that this
  /// model knows nothing about (reminder settings in Phase 5). A replacing
  /// write would silently delete them every time a goal changed.
  Future<Result<void>> save(UserProfile profile) => guardRequest(
        () => _refs.user(profile.uid).set(
              profile.toDto().toFirestore(),
              SetOptions(merge: true),
            ),
      );
}

extension on DocumentSnapshot<Json> {
  UserProfile toProfile() =>
      UserProfileDto.fromJson(data(), uid: id).toModel();
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(firestoreRefsProvider)),
);
