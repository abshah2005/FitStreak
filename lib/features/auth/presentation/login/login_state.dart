import 'package:flutter/foundation.dart';

/// Everything the login screen needs to render, in one immutable object.
/// The screen never keeps its own "isLoading" bool.
@immutable
class LoginState {
  const LoginState({this.isSubmitting = false, this.errorMessage});

  final bool isSubmitting;
  final String? errorMessage;

  LoginState copyWith({bool? isSubmitting, String? errorMessage, bool clearError = false}) =>
      LoginState(
        isSubmitting: isSubmitting ?? this.isSubmitting,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      );

  @override
  bool operator ==(Object other) =>
      other is LoginState &&
      other.isSubmitting == isSubmitting &&
      other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(isSubmitting, errorMessage);
}
