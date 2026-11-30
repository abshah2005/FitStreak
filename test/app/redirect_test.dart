import 'package:fitstreak/app/router/app_router.dart';
import 'package:fitstreak/features/auth/auth.dart';
import 'package:fitstreak/features/dashboard/dashboard.dart';
import 'package:fitstreak/features/profile/profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every rule about who is allowed to see what lives in `redirectFor`, and
/// it is a pure function, so it can be tested exhaustively with no widgets,
/// no Firebase and no navigation.
void main() {
  const user = AppUser(
    uid: 'u1',
    email: 'emily@example.com',
    emailVerified: true,
    displayName: 'Emily',
  );

  UserProfile profileWith({required bool onboardingComplete}) => UserProfile(
        uid: 'u1',
        name: 'Emily',
        email: 'emily@example.com',
        stepGoal: 10000,
        waterGoalMl: 2500,
        onboardingComplete: onboardingComplete,
      );

  const checking = AsyncLoading<SessionState>();
  final sessionFailed =
      AsyncError<SessionState>(Exception('offline'), StackTrace.empty);
  const signedOut = AsyncData<SessionState>(Unauthenticated());
  const signedIn = AsyncData<SessionState>(Authenticated(user));

  const profileLoading = AsyncLoading<UserProfile?>();
  const noProfileDocument = AsyncData<UserProfile?>(null);
  final profileFailed =
      AsyncError<UserProfile?>(Exception('permission denied'), StackTrace.empty);

  String? redirect({
    required AsyncValue<SessionState> session,
    required AsyncValue<UserProfile?> profile,
    required String from,
  }) =>
      redirectFor(session: session, profile: profile, location: from);

  group('while the session is unknown', () {
    for (final (label, session) in [
      ('still checking', checking),
      ('the check failed', sessionFailed),
    ]) {
      test('$label: stays on splash', () {
        expect(
          redirect(
            session: session,
            profile: profileLoading,
            from: AuthRoutes.splash,
          ),
          isNull,
        );
      });

      test('$label: sends every other screen to splash', () {
        for (final location in [
          DashboardRoutes.today,
          AuthRoutes.login,
          ProfileRoutes.onboarding,
          ProfileRoutes.profile,
        ]) {
          expect(
            redirect(
              session: session,
              profile: profileLoading,
              from: location,
            ),
            AuthRoutes.splash,
            reason: 'from $location',
          );
        }
      });
    }
  });

  group('signed out', () {
    test('may see login, register and password reset', () {
      for (final location in [
        AuthRoutes.login,
        AuthRoutes.register,
        AuthRoutes.forgotPassword,
      ]) {
        expect(
          redirect(
            session: signedOut,
            profile: noProfileDocument,
            from: location,
          ),
          isNull,
          reason: 'from $location',
        );
      }
    });

    test('is pushed off splash to login rather than left on a spinner', () {
      expect(
        redirect(
          session: signedOut,
          profile: noProfileDocument,
          from: AuthRoutes.splash,
        ),
        AuthRoutes.login,
      );
    });

    test('cannot reach the app or onboarding', () {
      for (final location in [
        DashboardRoutes.today,
        DashboardRoutes.progress,
        ProfileRoutes.profile,
        ProfileRoutes.edit,
        ProfileRoutes.onboarding,
      ]) {
        expect(
          redirect(
            session: signedOut,
            profile: noProfileDocument,
            from: location,
          ),
          AuthRoutes.login,
          reason: 'from $location',
        );
      }
    });
  });

  group('signed in, profile still loading', () {
    test('waits on splash', () {
      expect(
        redirect(
          session: signedIn,
          profile: profileLoading,
          from: AuthRoutes.splash,
        ),
        isNull,
      );
    });

    test('sends the app back to splash until the document arrives', () {
      expect(
        redirect(
          session: signedIn,
          profile: profileLoading,
          from: DashboardRoutes.today,
        ),
        AuthRoutes.splash,
      );
    });
  });

  group('signed in, onboarding not finished', () {
    final unfinished =
        AsyncData<UserProfile?>(profileWith(onboardingComplete: false));

    test('a missing document means onboarding', () {
      expect(
        redirect(
          session: signedIn,
          profile: noProfileDocument,
          from: DashboardRoutes.today,
        ),
        ProfileRoutes.onboarding,
      );
    });

    test('a document with onboardingComplete false also means onboarding', () {
      expect(
        redirect(
          session: signedIn,
          profile: unfinished,
          from: DashboardRoutes.today,
        ),
        ProfileRoutes.onboarding,
      );
    });

    test('stays put once on the onboarding screen', () {
      expect(
        redirect(
          session: signedIn,
          profile: noProfileDocument,
          from: ProfileRoutes.onboarding,
        ),
        isNull,
      );
    });

    test('cannot escape sideways into the app or back to login', () {
      for (final location in [
        AuthRoutes.splash,
        AuthRoutes.login,
        AuthRoutes.register,
        ProfileRoutes.profile,
      ]) {
        expect(
          redirect(
            session: signedIn,
            profile: noProfileDocument,
            from: location,
          ),
          ProfileRoutes.onboarding,
          reason: 'from $location',
        );
      }
    });
  });

  group('signed in and onboarded', () {
    final ready = AsyncData<UserProfile?>(profileWith(onboardingComplete: true));

    test('may move freely inside the app', () {
      for (final location in [
        DashboardRoutes.today,
        DashboardRoutes.progress,
        ProfileRoutes.profile,
        ProfileRoutes.edit,
      ]) {
        expect(
          redirect(session: signedIn, profile: ready, from: location),
          isNull,
          reason: 'from $location',
        );
      }
    });

    test('is kept out of the auth screens and onboarding', () {
      for (final location in [
        AuthRoutes.splash,
        AuthRoutes.login,
        AuthRoutes.register,
        AuthRoutes.forgotPassword,
        ProfileRoutes.onboarding,
      ]) {
        expect(
          redirect(session: signedIn, profile: ready, from: location),
          DashboardRoutes.today,
          reason: 'from $location',
        );
      }
    });
  });

  group('signed in but the profile could not be read', () {
    // Deliberate: rather than trap the user on a spinner, or force them back
    // through onboarding and risk overwriting a profile that exists, we let
    // them into the app where the screens show the error with a retry.
    test('is allowed into the app', () {
      expect(
        redirect(
          session: signedIn,
          profile: profileFailed,
          from: DashboardRoutes.today,
        ),
        isNull,
      );
    });

    test('is moved off splash rather than left waiting', () {
      expect(
        redirect(
          session: signedIn,
          profile: profileFailed,
          from: AuthRoutes.splash,
        ),
        DashboardRoutes.today,
      );
    });

    test('is not sent through onboarding', () {
      expect(
        redirect(
          session: signedIn,
          profile: profileFailed,
          from: ProfileRoutes.profile,
        ),
        isNot(ProfileRoutes.onboarding),
      );
    });
  });

  group('unknown locations', () {
    test('a signed-in user on an unknown path is left to the 404 screen', () {
      final ready =
          AsyncData<UserProfile?>(profileWith(onboardingComplete: true));
      expect(
        redirect(session: signedIn, profile: ready, from: '/nope'),
        isNull,
      );
    });

    test('a signed-out user on an unknown path goes to login', () {
      expect(
        redirect(
          session: signedOut,
          profile: noProfileDocument,
          from: '/nope',
        ),
        AuthRoutes.login,
      );
    });
  });
}
