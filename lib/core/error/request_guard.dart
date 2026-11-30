import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase/firebase_error_mapper.dart';
import '../network/api_error_mapper.dart';
import 'app_exception.dart';
import 'result.dart';

/// Wraps a repository call so it can never throw.
///
/// Every repository method in the app looks like this:
/// ```dart
/// Future<Result<UserProfile>> load(String uid) =>
///     guardRequest(() async => (await _api.fetch(uid)).toModel());
/// ```
///
/// Firestore errors, Firebase Auth errors, HTTP errors, bad document shapes
/// and plain bugs all come back as a [Failure] carrying a safe message, so no
/// screen ever has to wrap a call in try/catch and no raw error text can
/// reach the UI.
///
/// Order matters below: [FirebaseAuthException] is a subtype of
/// [FirebaseException], so it has to be caught first or auth errors would get
/// the generic Firestore mapping and lose their specific messages.
Future<Result<T>> guardRequest<T>(Future<T> Function() request) async {
  try {
    return Success(await request());
  } on FirebaseAuthException catch (e) {
    return Failure(FirebaseErrorMapper.fromAuth(e));
  } on FirebaseException catch (e) {
    return Failure(FirebaseErrorMapper.fromFirebase(e));
  } on GoogleSignInException catch (e) {
    return Failure(FirebaseErrorMapper.fromGoogleSignIn(e));
  } on DioException catch (e) {
    return Failure(ApiErrorMapper.fromDio(e));
  } on AppException catch (e) {
    // Already mapped — a repository threw it deliberately.
    return Failure(e);
  } catch (e, stack) {
    // Usually a document whose shape doesn't match its DTO (a TypeError).
    // Log it in debug so it gets noticed, but show the user something calm.
    debugPrint('guardRequest caught: $e\n$stack');
    return Failure(UnknownException('We received an unexpected response.', e));
  }
}
