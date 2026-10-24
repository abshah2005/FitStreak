import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically by default. For a
      // network-only app with sensitive data we want explicit "Try again"
      // buttons instead of silent background retries.
      retry: (retryCount, error) => null,
      child: const StorefrontApp(),
    ),
  );
}
