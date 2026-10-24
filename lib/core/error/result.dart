import 'app_exception.dart';

/// What every repository method returns.
///
/// Instead of "maybe it throws, maybe it doesn't", the return type itself
/// says the call can fail, and the compiler makes the caller handle both:
///
/// ```dart
/// switch (await repository.getProduct(id)) {
///   case Success(:final data):   // use data
///   case Failure(:final error):  // show error.message
/// }
/// ```
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);
  final AppException error;
}

extension ResultX<T> on Result<T> {
  /// Handy inside Riverpod providers: a thrown error becomes `AsyncError`,
  /// which the UI renders with `.when(error: ...)`.
  T getOrThrow() => switch (this) {
        Success(:final data) => data,
        Failure(:final error) => throw error,
      };

  bool get isSuccess => this is Success<T>;
}
