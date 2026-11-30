import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../firebase/firebase_providers.dart';
import 'debug_log_interceptor.dart';
import 'firebase_token_interceptor.dart';

/// The single configured HTTP client, used only for the Express backend.
///
/// Firestore and Firebase Auth do **not** go through here: their SDKs have
/// their own transport, offline queue and retry logic. This client exists for
/// the things Firestore cannot do from the phone — aggregates, streak
/// recalculation, leaderboards and report exports (Phase 6).
final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    sendTimeout: AppConfig.connectTimeout,
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
    headers: const {'Accept': 'application/json'},
  );

  // Bare client used only to replay a request after a forced token refresh.
  // It has no interceptors, so a retry cannot recurse.
  final retryClient = Dio(options);
  final dio = Dio(options);

  if (kDebugMode) {
    final logger = DebugLogInterceptor();
    retryClient.interceptors.add(logger);
    dio.interceptors.add(logger);
  }

  dio.interceptors.add(
    FirebaseTokenInterceptor(
      auth: ref.watch(firebaseAuthProvider),
      retryClient: retryClient,
    ),
  );

  ref.onDispose(() {
    dio.close(force: true);
    retryClient.close(force: true);
  });

  return dio;
});
