import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/prefs/local_prefs.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/offline_banner.dart';
import 'router/app_router.dart';

/// Root widget. Composition only: theme, router and app-wide chrome.
class FitStreakApp extends ConsumerWidget {
  const FitStreakApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'FitStreak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: ref.watch(appRouterProvider),
      // `builder` wraps every route, so anything here applies app-wide.
      builder: (context, child) =>
          OfflineBanner(child: child ?? const SizedBox.shrink()),
    );
  }
}
