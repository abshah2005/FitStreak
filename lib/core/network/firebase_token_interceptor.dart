import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Attaches the caller's Firebase ID token to every request to our Express
/// backend, and retries once with a fresh token if the backend rejects it.
///
/// This replaces the whole refresh-token apparatus a hand-rolled auth stack
/// needs. The Firebase SDK keeps the token fresh on its own and
/// `getIdToken()` returns a valid one, refreshing transparently when it is
/// close to expiry. The only case left to handle is a token the *backend*
/// rejects — clock skew, or a token minted just before the user's account
/// changed — and for that one forced refresh and one retry is enough.
class FirebaseTokenInterceptor extends Interceptor {
  FirebaseTokenInterceptor({required FirebaseAuth auth, required Dio retryClient})
      : _auth = auth,
        _retryClient = retryClient;

  final FirebaseAuth _auth;

  /// A bare Dio with no interceptors. Retrying through the main client would
  /// run this interceptor again and recurse.
  final Dio _retryClient;

  /// Marks a request that has already been retried once.
  static const String _retriedKey = 'fitstreak.token_retried';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _idToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra[_retriedKey] == true;

    if ((status != 401 && status != 403) || alreadyRetried) {
      handler.next(err);
      return;
    }

    // Force a brand-new token and send the request once more.
    final token = await _idToken(forceRefresh: true);
    if (token == null) {
      handler.next(err);
      return;
    }

    if (kDebugMode) debugPrint('[auth] token rejected, retrying with a fresh one');

    final options = err.requestOptions
      ..headers['Authorization'] = 'Bearer $token'
      ..extra[_retriedKey] = true;

    try {
      handler.resolve(await _retryClient.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Null when nobody is signed in, or when the token could not be fetched
  /// (offline, for instance). The request then goes out unauthenticated and
  /// the backend answers 401, which the UI already knows how to show.
  Future<String?> _idToken({bool forceRefresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return null;
    try {
      return await user.getIdToken(forceRefresh);
    } catch (error) {
      if (kDebugMode) debugPrint('[auth] could not get an ID token: $error');
      return null;
    }
  }
}
