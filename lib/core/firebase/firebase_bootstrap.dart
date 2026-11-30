import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../config/app_config.dart';

/// What the one-time Firebase startup managed to set up.
@immutable
class FirebaseBootstrap {
  const FirebaseBootstrap({required this.googleSignInReady});

  /// False when Google Sign-In could not be initialised. The login screen
  /// hides its Google button in that case rather than offering a button that
  /// is guaranteed to fail.
  final bool googleSignInReady;
}

/// Everything that must happen before the first frame, once.
///
/// Called from `main()`; the result is injected through
/// [firebaseBootstrapProvider].
Future<FirebaseBootstrap> bootstrapFirebase() async {
  // No generated `firebase_options.dart` here on purpose. This is an
  // Android-only app, and the google-services Gradle plugin compiles
  // `android/app/google-services.json` into Android resources that the SDK
  // reads by itself. Adding FlutterFire's generated options file would mean
  // the same configuration in two places that can disagree.
  await Firebase.initializeApp();

  // This IS FitStreak's offline mode. Reads fall back to the local cache and
  // writes queue until the connection returns, which is why there is no
  // hand-written sync layer anywhere in this codebase. Has to be set before
  // the first Firestore call.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  return FirebaseBootstrap(googleSignInReady: await _initialiseGoogleSignIn());
}

Future<bool> _initialiseGoogleSignIn() async {
  // In google_sign_in 7.x, `initialize()` must be called exactly once and
  // awaited before any other method on the instance.
  //
  // If it fails — nearly always a missing SHA-1 fingerprint in the Firebase
  // console, which surfaces on Android as `ApiException: 10` — we must not
  // take the whole app down with it. Email and password sign-in still works,
  // so report the failure and let the UI hide the Google button.
  try {
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleServerClientId.isEmpty
          ? null
          : AppConfig.googleServerClientId,
    );
    return GoogleSignIn.instance.supportsAuthenticate();
  } catch (error, stack) {
    debugPrint('[auth] Google Sign-In unavailable: $error\n$stack');
    return false;
  }
}

final firebaseBootstrapProvider = Provider<FirebaseBootstrap>(
  (ref) => throw StateError(
    'firebaseBootstrapProvider must be overridden in main(). '
    'See lib/main.dart.',
  ),
);
