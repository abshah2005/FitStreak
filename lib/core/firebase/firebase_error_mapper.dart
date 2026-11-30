// FirebaseException comes from firebase_core and is re-exported by both the
// auth and firestore packages, so importing firebase_auth covers both.
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../error/app_exception.dart';

/// Translates Firebase and Google Sign-In errors into app-level
/// [AppException]s.
///
/// This is the only file that knows those error codes exist, the same way
/// `ApiErrorMapper` is the only file that knows about `DioException`.
///
/// One deliberate choice runs through the auth cases: **never reveal whether
/// an email address is registered.** `user-not-found` and `wrong-password`
/// both become the same "Email or password is incorrect", because answering
/// them differently turns the login screen into a tool for discovering who
/// has an account.
abstract final class FirebaseErrorMapper {
  static AppException fromAuth(FirebaseAuthException e) {
    switch (e.code) {
      // All four mean "those credentials don't work". Same message for all.
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'wrong-password':
      case 'user-not-found':
        return const BadRequestException('Email or password is incorrect.');

      case 'invalid-email':
        return const BadRequestException('That email address is not valid.');

      case 'email-already-in-use':
        return const BadRequestException(
          'That email is already registered. Try signing in instead.',
        );

      case 'weak-password':
        return const BadRequestException(
          'Please choose a password of at least 6 characters.',
        );

      case 'user-disabled':
        return const UnauthorizedException('This account has been disabled.');

      case 'too-many-requests':
        return const BadRequestException(
          'Too many attempts. Please wait a few minutes and try again.',
        );

      case 'network-request-failed':
        return const NetworkException();

      case 'operation-not-allowed':
        // Thrown when the sign-in provider is switched off in the Firebase
        // console. A configuration mistake, not something the user did.
        return const ServerException(
          message: 'This sign-in method is not enabled. Please contact support.',
        );

      case 'account-exists-with-different-credential':
        return const BadRequestException(
          'This email is already registered with a different sign-in method.',
        );

      case 'requires-recent-login':
        return const UnauthorizedException(
          'Please sign in again to confirm this change.',
        );

      default:
        return UnknownException('Could not complete sign in.', e);
    }
  }

  /// Firestore and the other Firebase SDKs share a `FirebaseException` whose
  /// `code` is a gRPC status name.
  static AppException fromFirebase(FirebaseException e) {
    switch (e.code) {
      case 'unavailable':
      case 'network-error':
        return const NetworkException();

      case 'deadline-exceeded':
        return const RequestTimeoutException();

      case 'permission-denied':
        // Either the rules rejected it or the user's session is stale. From
        // the UI's point of view both mean "you are not allowed to do this".
        return const UnauthorizedException(
          'You do not have permission to do that.',
        );

      case 'unauthenticated':
        return const UnauthorizedException();

      case 'not-found':
        return const NotFoundException();

      case 'already-exists':
        return const BadRequestException('That already exists.');

      case 'resource-exhausted':
        // Firestore's free-tier quota, most likely. Worth recognising
        // explicitly because the fix is ours, not the user's.
        return const ServerException(
          message: 'The service is busy right now. Please try again later.',
        );

      case 'failed-precondition':
        // Usually a missing composite index in development.
        return const ServerException(
          message: 'Something went wrong on our side. Please try again later.',
        );

      case 'cancelled':
        return const OperationCancelledException();

      default:
        return UnknownException('Something unexpected happened.', e);
    }
  }

  /// Google Sign-In v7 reports everything through [GoogleSignInException].
  static AppException fromGoogleSignIn(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.canceled:
        return const OperationCancelledException(
          'Google sign-in was cancelled.',
        );

      case GoogleSignInExceptionCode.interrupted:
      case GoogleSignInExceptionCode.uiUnavailable:
        return const UnknownException(
          'Google sign-in was interrupted. Please try again.',
        );

      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        // Almost always a missing SHA-1 fingerprint in the Firebase console,
        // which surfaces on Android as `ApiException: 10`. The user can do
        // nothing about it, so say so plainly rather than blaming them.
        return const ServerException(
          message: 'Google sign-in is not set up correctly for this app. '
              'Please use email and password for now.',
        );

      default:
        return UnknownException('Could not sign in with Google.', e);
    }
  }
}
