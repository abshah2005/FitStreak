import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../error/app_exception.dart';
import '../error/result.dart';
import 'api_error_mapper.dart';

/// Wraps a repository call so it can never throw.
///
/// Every repository method looks like:
/// ```dart
/// Future<Result<Product>> getProduct(int id) =>
///     guardRequest(() async => (await _api.getProduct(id)).toModel());
/// ```
/// Network errors, bad JSON and unexpected bugs all come back as a
/// [Failure] with a safe message, instead of crashing a screen.
Future<Result<T>> guardRequest<T>(Future<T> Function() request) async {
  try {
    return Success(await request());
  } on DioException catch (e) {
    return Failure(ApiErrorMapper.fromDio(e));
  } on AppException catch (e) {
    return Failure(e);
  } catch (e, stack) {
    // Usually a JSON shape mismatch (TypeError) in a DTO. Log it in debug so
    // you notice, but give the user a calm message.
    debugPrint('guardRequest caught: $e\n$stack');
    return Failure(UnknownException('We received an unexpected response.', e));
  }
}
