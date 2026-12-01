import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/app_theme.dart';
import '../core/design/tokens.dart';
import '../core/prefs/local_prefs.dart';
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
      // Switching the theme on the Profile tab cross-fades the whole app
      // rather than hard-cutting. `MaterialApp` lerps the entire `ThemeData`
      // over this duration, and because every one of our `ThemeExtension`s
      // implements `lerp`, the custom tokens travel with the scheme instead
      // of snapping while the rest fades.
      themeAnimationDuration: AppMotion.standardSet.large,
      themeAnimationCurve: AppMotion.standardSet.inPlace,
      routerConfig: ref.watch(appRouterProvider),
      // `builder` wraps every route, so anything here applies app-wide.
      builder: (context, child) => _AppChrome(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// System bar tinting plus the offline strip.
///
/// Separated from [FitStreakApp] because it has to sit *below*
/// `MaterialApp`, where `Theme.of(context)` is the real animated theme —
/// read above it, the status bar would be tinted for the wrong brightness
/// for the length of the cross-fade.
class _AppChrome extends StatelessWidget {
  const _AppChrome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleFor(context.colors),
      child: OfflineBanner(child: child),
    );
  }
}
