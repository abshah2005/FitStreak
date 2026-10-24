/// Central place for environment-level settings.
///
/// In a real project these usually come from `--dart-define` or flavors
/// (dev / staging / prod). Keeping them in one file means nothing else in the
/// codebase hardcodes a URL or a timeout.
abstract final class AppConfig {
  /// Free public API with real login + refresh tokens: https://dummyjson.com
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// Deliberately short so you can watch the refresh-token flow happen.
  /// Log in, wait ~1 minute, then pull to refresh: the debug console shows
  /// `401 -> refreshing token -> retry`.
  static const int accessTokenLifetimeMinutes = 1;

  /// Signs the user out after this long without any touch on the screen.
  static const Duration inactivityTimeout = Duration(minutes: 5);

  static const int pageSize = 20;

  /// Certificate pinning. Off by default because public API certificates
  /// rotate and you don't control dummyjson.com.
  ///
  /// For your own backend: get the SHA-256 of your server's leaf certificate
  ///   openssl s_client -connect api.yourapp.com:443 </dev/null \
  ///     | openssl x509 -outform der | openssl dgst -sha256
  /// put it below (lowercase hex, no colons) and flip the flag.
  static const bool enableCertificatePinning = false;
  static const List<String> pinnedCertificateSha256 = <String>[];
}
