import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthEvent {
  /// The refresh token was rejected. The user must sign in again.
  sessionExpired,
}

/// A tiny broadcast channel from the network layer up to the session.
///
/// Why it exists: the auth interceptor (core) must be able to say "the
/// session is dead", but it can't depend on the SessionController (feature),
/// because the SessionController depends on Dio, which depends on the
/// interceptor. That would be a dependency cycle. An event bus with no
/// dependencies of its own breaks the cycle.
class AuthEventBus {
  final _controller = StreamController<AuthEvent>.broadcast();

  Stream<AuthEvent> get events => _controller.stream;

  void emit(AuthEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  Future<void> dispose() => _controller.close();
}

final authEventBusProvider = Provider<AuthEventBus>((ref) {
  final bus = AuthEventBus();
  ref.onDispose(bus.dispose);
  return bus;
});
