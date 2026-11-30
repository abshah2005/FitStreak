import 'dart:io';

import 'package:dio/dio.dart';

import '../error/app_exception.dart';

/// Translates Dio's transport-level errors into app-level [AppException]s.
///
/// This is the only file in the app that knows what a [DioException] looks
/// like. If you ever swap Dio for another client, this is what you rewrite.
abstract final class ApiErrorMapper {
  static AppException fromDio(DioException e) {
    // A `default` branch on purpose: newer Dio versions add enum values
    // (e.g. `transformTimeout`) and an exhaustive switch would stop compiling.
    switch (e.type) {
      case DioExceptionType.connectionTimeout ||
            DioExceptionType.sendTimeout ||
            DioExceptionType.receiveTimeout:
        return const RequestTimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badCertificate:
        return const InsecureConnectionException();
      case DioExceptionType.badResponse:
        return _fromStatus(e.response?.statusCode, _serverMessage(e.response?.data));
      case DioExceptionType.cancel:
        return const UnknownException('The request was cancelled.');
      default:
        final cause = e.error;
        if (cause is SocketException) return const NetworkException();
        if (cause is HandshakeException) return const InsecureConnectionException();
        if (cause is AppException) return cause;
        return UnknownException('Something unexpected happened.', e);
    }
  }

  static AppException _fromStatus(int? status, String? serverMessage) {
    if (status == null) return const ServerException();
    if (status == 400 || status == 422) {
      return serverMessage != null
          ? BadRequestException(serverMessage)
          : const BadRequestException();
    }
    if (status == 401 || status == 403) return const UnauthorizedException();
    if (status == 404) return const NotFoundException();
    if (status >= 500) return ServerException(statusCode: status);
    return ServerException(statusCode: status, message: serverMessage ?? 'Request failed ($status).');
  }

  /// Our Express backend sends `{ "message": "..." }` on every error, so
  /// this reads that one field and ignores anything else in the body.
  static String? _serverMessage(Object? body) {
    if (body is Map<String, dynamic>) {
      final message = body['message'];
      if (message is String && message.isNotEmpty) return message;
    }
    return null;
  }
}
