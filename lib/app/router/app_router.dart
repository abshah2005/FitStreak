import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth.dart';
import '../../features/products/products.dart';
import '../../features/profile/profile.dart';
import '../shell/home_shell.dart';

/// The router is the only place that decides WHERE the user can be.
///
/// Screens never check "am I logged in?". Instead, [_redirect] runs on every
/// navigation and every time the session changes, and sends the user to the
/// right place. Sign out from anywhere -> you land on /login. Token dies in
/// the background -> same thing. No screen has to handle it.
final appRouterProvider = Provider<GoRouter>((ref) {
  // GoRouter needs a Listenable to know when to re-run redirect. We bump
  // this every time the session state changes.
  final sessionChanges = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (previous, next) => sessionChanges.value++);

  final router = GoRouter(
    initialLocation: AuthRoutes.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        _redirect(ref.read(sessionControllerProvider), state.matchedLocation),
    routes: [
      GoRoute(
        path: AuthRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AuthRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      // Bottom-nav shell. Each branch keeps its own navigation stack, so
      // switching tabs doesn't lose your scroll position or open detail page.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ProductsRoutes.list,
                builder: (context, state) => const ProductsListScreen(),
                routes: [
                  GoRoute(
                    path: ProductsRoutes.detailSegment,
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      return id == null
                          ? const _NotFoundScreen()
                          : ProductDetailScreen(productId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ProfileRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    sessionChanges.dispose();
  });
  return router;
});

/// Pure function: (session, where you are) -> where you should be, or null
/// to stay. Pure means easy to unit test (see test/app/redirect_test.dart).
@visibleForTesting
String? redirectFor(AsyncValue<SessionState> session, String location) =>
    _redirect(session, location);

String? _redirect(AsyncValue<SessionState> session, String location) {
  final onSplash = location == AuthRoutes.splash;
  final onLogin = location == AuthRoutes.login;

  return switch (session) {
    // Signed in: keep them out of splash and login.
    AsyncData(value: Authenticated()) => onSplash || onLogin ? ProductsRoutes.list : null,
    // Signed out: only the login screen is allowed.
    AsyncData(value: Unauthenticated()) => onLogin ? null : AuthRoutes.login,
    // Still checking, or the check failed: the splash screen handles both.
    _ => onSplash ? null : AuthRoutes.splash,
  };
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Page not found'),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go(ProductsRoutes.list),
              child: const Text('Go to products'),
            ),
          ],
        ),
      ),
    );
  }
}
