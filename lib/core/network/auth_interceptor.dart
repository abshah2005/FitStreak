import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_endpoints.dart';

/// Attaches the access token to every request and transparently refreshes
/// it when the server answers 401.
///
/// Flow for an expired token:
///   GET /auth/products  -> 401
///   POST /auth/refresh  -> new access + refresh token (saved securely)
///   GET /auth/products  -> retried once with the new token -> 200
///
/// It extends [QueuedInterceptor], so if five requests fail with 401 at the
/// same moment they are handled one after another: the first one refreshes,
/// the other four notice the token already changed and simply retry.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required TokenStorage tokenStorage,
    required Dio plainDio,
    required void Function() onSessionExpired,
  })  : _tokenStorage = tokenStorage,
        _plainDio = plainDio,
        _onSessionExpired = onSessionExpired;

  final TokenStorage _tokenStorage;

  /// A Dio WITHOUT this interceptor, used for the refresh call and the retry.
  /// Using the main Dio here could deadlock the queue or loop forever.
  final Dio _plainDio;

  final void Function() _onSessionExpired;

  /// Put `extra: {AuthInterceptor.skipAuth: true}` on requests that must not
  /// carry a token (login, register, forgot password).
  static const skipAuth = 'auth.skip';
  static const _retried = 'auth.retried';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipAuth] != true) {
      final token = await _tokenStorage.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;

    if (!isUnauthorized || options.extra[skipAuth] == true || options.extra[_retried] == true) {
      handler.next(err);
      return;
    }

    try {
      final newToken = await _freshAccessToken(sentHeader: options.headers['Authorization']);
      if (newToken == null) {
        _onSessionExpired();
        handler.next(err);
        return;
      }

      options.headers['Authorization'] = 'Bearer $newToken';
      options.extra[_retried] = true;
      final response = await _plainDio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      // e.g. secure storage failed. Never leave the handler hanging,
      // or the request would wait forever.
      handler.next(err);
    }
  }

  /// Returns a usable access token, or null if the session is truly over.
  Future<String?> _freshAccessToken({required Object? sentHeader}) async {
    // Another queued request may have refreshed already while we waited.
    final current = await _tokenStorage.readAccessToken();
    if (current != null && sentHeader != 'Bearer $current') return current;

    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null) return null;

    if (kDebugMode) debugPrint('[auth] access token rejected, refreshing...');
    try {
      final response = await _plainDio.post<Map<String, dynamic>>(
        ApiEndpoints.refreshToken,
        data: <String, Object>{
          'refreshToken': refreshToken,
          'expiresInMins': AppConfig.accessTokenLifetimeMinutes,
        },
      );
      final body = response.data ?? const <String, dynamic>{};
      final access = body['accessToken'];
      final refresh = body['refreshToken'];
      if (access is! String || refresh is! String) return null;

      await _tokenStorage.saveTokens(accessToken: access, refreshToken: refresh);
      if (kDebugMode) debugPrint('[auth] token refreshed, retrying request');
      return access;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      // The refresh token itself is invalid or expired: session is over.
      if (status == 400 || status == 401 || status == 403) {
        await _tokenStorage.clear();
        return null;
      }
      // Network problem during refresh: keep the session, surface the error.
      rethrow;
    }
  }
}
