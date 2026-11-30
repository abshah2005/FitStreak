import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth.dart';
import '../../features/dashboard/dashboard.dart';
import '../../features/habits/habits.dart';
import '../../features/profile/profile.dart';
import '../shell/home_shell.dart';

/// The router is the only place that decides *where* the user can be.
///
/// No screen ever asks "am I signed in?" or "have I onboarded?". Instead
/// [redirectFor] runs on every navigation and every time the session or the
/// profile document changes. Sign out from anywhere and you land on the
/// login screen; finish onboarding and you land on Today. Nothing else has
/// to know.
final appRouterProvider = Provider<GoRouter>((ref) {
  // GoRouter needs a Listenable to know when to re-run the redirect. Both
  // inputs to the decision bump it.
  final refreshSignal = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, __) => refreshSignal.value++);
  ref.listen(userProfileProvider, (_, __) => refreshSignal.value++);

  final router = GoRouter(
    initialLocation: AuthRoutes.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refreshSignal,
    redirect: (context, state) => redirectFor(
      session: ref.read(sessionProvider),
      profile: ref.read(userProfileProvider),
      location: state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: AuthRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AuthRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AuthRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AuthRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // Outside the tab shell: until this is done there is nothing to
      // navigate to.
      GoRoute(
        path: ProfileRoutes.onboarding,
        builder: (context, state) => const ProfileFormScreen(),
      ),
      // Bottom-nav shell. Each branch keeps its own navigation stack, so
      // switching tabs does not lose a scroll position or an open screen.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: DashboardRoutes.today,
                builder: (context, state) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HabitsRoutes.list,
                builder: (context, state) => const HabitsScreen(),
                routes: [
                  GoRoute(
                    path: HabitsRoutes.editSegment,
                    builder: (context, state) =>
                        HabitFormScreen(habit: state.extra as Habit?),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: DashboardRoutes.progress,
                builder: (context, state) => const ProgressScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ProfileRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: ProfileRoutes.editSegment,
                    builder: (context, state) =>
                        const ProfileFormScreen(isEditing: true),
                  ),
                ],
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
    refreshSignal.dispose();
  });
  return router;
});

/// Pure function: (session, profile, where you are) -> where you should be,
/// or null to stay put.
///
/// Pure so it can be unit-tested exhaustively without a widget tree — see
/// `test/app/redirect_test.dart`. Every rule about who can see what lives
/// here and nowhere else.
@visibleForTesting
String? redirectFor({
  required AsyncValue<SessionState> session,
  required AsyncValue<UserProfile?> profile,
  required String location,
}) {
  final onSplash = location == AuthRoutes.splash;
  final onOnboarding = location == ProfileRoutes.onboarding;

  // 1. Firebase has not told us who the user is yet, or the check failed.
  //    The splash screen covers both, including the retry.
  final sessionState = session.value;
  if (sessionState == null) return onSplash ? null : AuthRoutes.splash;

  // 2. Signed out: only the public auth screens are allowed. Splash is in
  //    `publicRoutes` but is excluded here — there is nothing left to wait
  //    for, so sitting on a spinner would be a dead end.
  if (sessionState is Unauthenticated) {
    final allowed = !onSplash && AuthRoutes.publicRoutes.contains(location);
    return allowed ? null : AuthRoutes.login;
  }

  // 3. Signed in, still reading the profile document for the first time.
  if (profile.isLoading && !profile.hasValue) {
    return onSplash ? null : AuthRoutes.splash;
  }

  // A missing document, or one that never finished onboarding, both mean
  // the same thing.
  final profileValue = profile.value;
  final needsOnboarding =
      profile.hasValue && (profileValue == null || !profileValue.onboardingComplete);

  if (needsOnboarding) return onOnboarding ? null : ProfileRoutes.onboarding;

  // If the profile could not be read at all (`hasError` with no value) we
  // deliberately fall through to the app rather than trapping the user on a
  // spinner or forcing them back through onboarding, which could overwrite
  // a profile that exists. The screens show the error with a retry.

  // 4. Fully set up: keep them out of the auth screens and onboarding.
  if (onOnboarding || AuthRoutes.publicRoutes.contains(location)) {
    return DashboardRoutes.today;
  }
  return null;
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
              onPressed: () => context.go(DashboardRoutes.today),
              child: const Text('Go to today'),
            ),
          ],
        ),
      ),
    );
  }
}
