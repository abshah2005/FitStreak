/// Every error the UI can see is one of these.
///
/// Repositories convert low-level errors (DioException, SocketException,
/// bad JSON) into an [AppException], so ViewModels and widgets never need to
/// know Dio exists. Because the class is `sealed`, a `switch` over it is
/// checked by the compiler for missing cases.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// Safe, human-readable text. Never put stack traces or server internals here.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

final class RequestTimeoutException extends AppException {
  const RequestTimeoutException([
    super.message = 'The server took too long to respond. Please try again.',
  ]);
}

/// 401 / 403, or a refresh token that no longer works.
final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]);
}

/// 400 with a message from the server, e.g. "Invalid credentials".
final class BadRequestException extends AppException {
  const BadRequestException([super.message = 'The request was not valid.']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'We could not find what you asked for.']);
}

final class ServerException extends AppException {
  const ServerException({
    this.statusCode,
    String message = 'Something went wrong on our side. Please try again later.',
  }) : super(message);

  final int? statusCode;
}

/// TLS handshake failed or a pinned certificate did not match.
final class InsecureConnectionException extends AppException {
  const InsecureConnectionException([
    super.message = 'A secure connection could not be verified.',
  ]);
}

final class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something unexpected happened.',
    this.cause,
  ]);

  /// Original error, kept for logging / crash reporting. Not shown to users.
  final Object? cause;
}
