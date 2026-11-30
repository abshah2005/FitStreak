/// Every environment-level setting and tunable default in one place.
///
/// Nothing else in the codebase hardcodes a URL, a timeout or a goal. In a
/// bigger project these would come from flavors; here they come from
/// `--dart-define` with sensible defaults.
abstract final class AppConfig {
  /// The Express backend (Phase 6). It serves aggregates, streaks and
  /// reports; it is never used for logging water or steps.
  ///
  /// `10.0.2.2` is how the Android emulator reaches `localhost` on your
  /// machine. On a physical phone pass your laptop's LAN address:
  ///   flutter run --dart-define=API_BASE_URL=http://192.168.1.14:3000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// The OAuth **web** client ID (client_type 3) from the Firebase console.
  ///
  /// On Android, Google Sign-In needs this to return an ID token that
  /// Firebase will accept. Normally the google-services Gradle plugin
  /// generates it as the `default_web_client_id` string resource and the
  /// plugin finds it automatically — but that only happens once a SHA-1
  /// fingerprint has been registered, which is what creates the OAuth
  /// clients in the first place.
  ///
  /// Leave empty to rely on the generated resource. Override it only if you
  /// need to force a specific client:
  ///   flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=....apps.googleusercontent.com
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  // ---------------------------------------------------------------------
  // Defaults for a new profile. The user can change all of these later;
  // these are only what we assume before they tell us anything.
  // ---------------------------------------------------------------------

  static const int defaultStepGoal = 10000;

  /// Water goal is derived from body weight: 35 ml per kg is the common
  /// rule of thumb. Used only to *suggest* a goal during onboarding.
  static const double waterMlPerKg = 35;
  static const int fallbackWaterGoalMl = 2500;

  /// One-tap logging amounts on the water screen.
  static const List<int> waterCupSizesMl = <int>[250, 500, 750];

  /// Stride length is estimated from height. Used to turn a step count into
  /// a distance; see `StepMath` in the steps feature (Phase 3).
  static const double strideToHeightRatio = 0.415;
  static const double fallbackStrideCm = 75;

  /// Used for the calorie estimate when `UserProfile.weightKg` is null.
  static const double fallbackWeightKg = 70;

  /// Walking energy cost, kcal per kg of body weight per km. An
  /// approximation (published values run 0.53-0.57) and reported as such.
  static const double kcalPerKgPerKm = 0.57;

  // ---------------------------------------------------------------------
  // Step syncing. The pedometer can fire many times a second; writing each
  // reading to Firestore would exhaust the free tier's daily write quota in
  // about a week. So we buffer and flush on whichever comes first.
  // ---------------------------------------------------------------------

  static const Duration stepFlushInterval = Duration(minutes: 1);
  static const int stepFlushDelta = 50;
}
