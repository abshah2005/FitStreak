import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../config/app_config.dart';

/// Rejects any TLS connection whose leaf certificate is not one we pinned.
///
/// Protects against man-in-the-middle attacks even if the device trusts a
/// rogue CA (common on rooted phones or corporate proxies).
/// Controlled by [AppConfig.enableCertificatePinning].
void applyCertificatePinning(Dio dio) {
  if (!AppConfig.enableCertificatePinning || AppConfig.pinnedCertificateSha256.isEmpty) {
    return;
  }

  dio.httpClientAdapter = IOHttpClientAdapter(
    validateCertificate: (certificate, host, port) {
      if (certificate == null) return false;
      final fingerprint = sha256.convert(certificate.der).toString();
      return AppConfig.pinnedCertificateSha256.contains(fingerprint);
    },
  );
}
