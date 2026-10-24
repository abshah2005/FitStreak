import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/connectivity/connectivity_gate.dart';
import '../core/theme/app_theme.dart';
import 'router/app_router.dart';
import 'widgets/inactivity_guard.dart';

/// Root widget. Composition only: theme, router and app-wide guards.
class StorefrontApp extends ConsumerWidget {
  const StorefrontApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Storefront',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: ref.watch(appRouterProvider),
      // `builder` wraps every route. Anything here applies app-wide.
      builder: (context, child) => InactivityGuard(
        child: ConnectivityGate(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
