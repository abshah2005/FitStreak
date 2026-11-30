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

/// The user backed out of something they started, for example dismissing the
/// Google account picker.
///
/// Not a failure. ViewModels catch this one and simply stop their loading
/// spinner — showing "an error occurred" because someone changed their mind
/// is the most common way a sign-in screen feels broken.
final class OperationCancelledException extends AppException {
  const OperationCancelledException([super.message = 'Cancelled.']);
}

/// The user declined a runtime permission we cannot work without, such as
/// activity recognition for the step counter.
///
/// Carries [permissionLabel] so one screen can say "Allow activity
/// recognition" and another "Allow notifications" from the same error type,
/// and [isPermanent] when the user picked "Don't ask again" — in that case
/// the only way forward is the system settings screen.
final class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    required this.permissionLabel,
    this.isPermanent = false,
    String? message,
  }) : super(message ?? 'FitStreak needs permission to continue.');

  final String permissionLabel;
  final bool isPermanent;
}

/// This phone has no step-counting hardware.
///
/// Not every Android device exposes `TYPE_STEP_COUNTER`, especially older or
/// budget models. The steps feature catches this and offers manual entry
/// instead of showing a broken screen.
final class SensorUnavailableException extends AppException {
  const SensorUnavailableException([
    super.message = 'This phone does not have a step sensor. '
        'You can still enter your steps by hand.',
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
