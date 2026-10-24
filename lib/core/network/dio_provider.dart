import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_event_bus.dart';
import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'auth_interceptor.dart';
import 'certificate_pinning.dart';
import 'debug_log_interceptor.dart';

/// The single configured HTTP client for the whole app.
///
/// Every feature API receives this through `ref.watch(dioProvider)`, so
/// timeouts, auth and pinning are set up once, here, and nowhere else.
/// In tests you replace it with `dioProvider.overrideWithValue(fakeDio)`.
final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: AppConfig.baseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    sendTimeout: AppConfig.connectTimeout,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
    headers: const {'Accept': 'application/json'},
  );

  // Bare client for token refresh + retry (see AuthInterceptor for why).
  final plainDio = Dio(options);
  final dio = Dio(options);

  applyCertificatePinning(plainDio);
  applyCertificatePinning(dio);

  if (kDebugMode) {
    final logger = DebugLogInterceptor();
    plainDio.interceptors.add(logger);
    dio.interceptors.add(logger);
  }

  final bus = ref.watch(authEventBusProvider);
  dio.interceptors.add(
    AuthInterceptor(
      tokenStorage: ref.watch(tokenStorageProvider),
      plainDio: plainDio,
      onSessionExpired: () => bus.emit(AuthEvent.sessionExpired),
    ),
  );

  ref.onDispose(() {
    dio.close(force: true);
    plainDio.close(force: true);
  });

  return dio;
});
