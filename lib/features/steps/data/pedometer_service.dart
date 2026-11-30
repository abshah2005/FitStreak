import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedometer/pedometer.dart';

import '../../../core/error/app_exception.dart';

/// Wraps `pedometer`'s raw cumulative step stream.
///
/// This is deliberately the thinnest possible layer: it does no
/// reconciliation and knows nothing about days or Firestore. It exists only
/// so [StepTrackingController] (and its tests) never import `package:pedometer`
/// directly, and so a platform error becomes the app's own
/// [SensorUnavailableException] instead of a raw plugin exception.
class PedometerService {
  /// Steps since the device last booted. Emits immediately with the
  /// sensor's last known value on subscription, which is what makes a fresh
  /// subscription on `AppLifecycleState.resumed` double as a reconciliation.
  Stream<int> rawStepStream() => Pedometer.stepCountStream.map((event) => event.steps).handleError(
        (Object error, StackTrace stack) {
          Error.throwWithStackTrace(const SensorUnavailableException(), stack);
        },
      );
}

final pedometerServiceProvider = Provider<PedometerService>((ref) => PedometerService());
