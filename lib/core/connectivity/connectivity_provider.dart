import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `true` while the device has a network interface (Wi-Fi, mobile, etc).
///
/// Note: having Wi-Fi doesn't guarantee the internet works (captive portals,
/// dead routers). The real proof is a request succeeding, which is why
/// repositories still map connection errors to `NetworkException`.
final connectivityStatusProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  yield _isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(_isOnline).distinct();
});

bool _isOnline(List<ConnectivityResult> results) =>
    results.any((r) => r != ConnectivityResult.none);
