import 'package:fitstreak/app/app.dart';
import 'package:fitstreak/core/firebase/firebase_bootstrap.dart';
import 'package:fitstreak/core/prefs/local_prefs.dart';
import 'package:fitstreak/features/auth/auth.dart';
import 'package:fitstreak/features/profile/profile.dart';
import 'package:fitstreak/features/steps/application/step_tracking_controller.dart';
import 'package:fitstreak/features/steps/models/steps_state.dart';
import 'package:fitstreak/core/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Boots the real app with Firebase replaced at the provider boundary.
///
/// `sessionProvider` and `userProfileProvider` are overridden rather than
/// mocking FirebaseAuth, which is exactly why they exist as separate
/// providers: the whole router, shell and profile screen run for real
/// against fixed inputs.
const _user = AppUser(
  uid: 'u1',
  email: 'emily@example.com',
  emailVerified: true,
  displayName: 'Emily Stone',
);

final _profile = UserProfile(
  uid: 'u1',
  name: 'Emily Stone',
  email: 'emily@example.com',
  age: 25,
  weightKg: 70,
  heightCm: 170,
  gender: Gender.female,
  stepGoal: 10000,
  waterGoalMl: 2450,
  onboardingComplete: true,
  createdAt: DateTime.utc(2026, 1, 1),
);

class _FakeStepTrackingController extends StepTrackingController {
  @override
  StepsState build() =>
      const StepsReady(todaySteps: 4200, distanceM: 3200, calories: 155, goal: 10000);
}

Future<void> _pumpApp(
  WidgetTester tester, {
  SessionState session = const Authenticated(_user),
  UserProfile? profile,
  bool googleSignInReady = true,
}) async {
  // The default 800x600 test surface is a landscape desktop window, which
  // these screens are not designed for: content ends up behind the bottom
  // navigation bar and taps land on it instead. A tall surface keeps these
  // tests about behaviour rather than about scroll offsets.
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final prefs = await SharedPreferences.getInstance();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseBootstrapProvider.overrideWithValue(
          FirebaseBootstrap(googleSignInReady: googleSignInReady),
        ),
        sessionProvider.overrideWith((ref) => Stream.value(session)),
        userProfileProvider.overrideWith((ref) => Stream.value(profile)),
        // The real controller starts a permission_handler platform call and
        // shows an indeterminate spinner while it resolves, neither of
        // which plays well with a plugin-less test binding or
        // pumpAndSettle. These tests are about the shell, not the sensor.
        stepTrackingControllerProvider.overrideWith(_FakeStepTrackingController.new),
      ],
      // Same as main(): no silent background retries, so nothing leaves a
      // pending timer behind in a test.
      retry: (retryCount, error) => null,
      child: const FitStreakApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// `AppField` renders its label as a sibling `Text` above the input rather
/// than as an `InputDecoration.labelText`, so the field is found by walking
/// up to the shared `AppField` and back down to its `TextField`.
TextField _textFieldFor(WidgetTester tester, String label) =>
    tester.widget<TextField>(
      find.descendant(
        of: find.ancestor(of: find.text(label), matching: find.byType(AppField)),
        matching: find.byType(TextField),
      ),
    );

void main() {
  group('signed in and onboarded', () {
    testWidgets('lands on the Today tab', (tester) async {
      await _pumpApp(tester, profile: _profile);

      // The greeting carries the screen, not an AppBar title.
      expect(find.textContaining('Good '), findsOne);
      expect(find.byType(AppNavBar), findsOne);
    });

    testWidgets('has all four destinations', (tester) async {
      await _pumpApp(tester, profile: _profile);

      final bar = tester.widget<AppNavBar>(find.byType(AppNavBar));
      expect(bar.items.length, 4);
      expect(bar.currentIndex, 0);
    });

    testWidgets('each tab shows its own screen', (tester) async {
      await _pumpApp(tester, profile: _profile);

      await tester.tap(find.byIcon(Icons.checklist_outlined));
      await tester.pumpAndSettle();
      expect(find.text('The things you do every day'), findsOne);

      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pumpAndSettle();
      expect(find.text('How the last few days went'), findsOne);

      await tester.tap(find.byIcon(Icons.bolt_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Good '), findsOne);
    });

    testWidgets('the Profile tab shows the real profile', (tester) async {
      await _pumpApp(tester, profile: _profile);

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();

      // 'Profile' is also the nav bar's label for this tab, so the
      // assertion is scoped to the screen's own header.
      expect(
        find.descendant(
          of: find.byType(ScreenHeader),
          matching: find.text('Profile'),
        ),
        findsOne,
      );
      expect(find.text('Emily Stone'), findsOne);
      expect(find.text('emily@example.com'), findsOne);
      // Goals are animated counters, so the digits are grouped and the
      // unit is a separate label beside them.
      expect(find.text('10,000'), findsOne);
      expect(find.text('2,450'), findsOne);
      // BMI is shown only when weight and height are both known.
      expect(find.textContaining('24.2'), findsOne);
      expect(find.textContaining('Healthy'), findsOne);
    });

    testWidgets('picking a theme persists it', (tester) async {
      await _pumpApp(tester, profile: _profile);

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Dark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('theme_mode'), 'dark');
      expect(LocalPrefs(prefs).themeMode, ThemeMode.dark);
    });

    testWidgets('signing out asks for confirmation first', (tester) async {
      await _pumpApp(tester, profile: _profile);

      await tester.tap(find.byIcon(Icons.person_outline_rounded));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Sign out').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out').last);
      await tester.pumpAndSettle();

      // An accidental sign-out means finding your password again, so it is
      // confirmed in a sheet.
      expect(find.text('Sign out?'), findsOne);
      expect(find.text('Cancel'), findsOne);
    });
  });

  group('signed out', () {
    testWidgets('is sent to the login screen', (tester) async {
      await _pumpApp(tester, session: const Unauthenticated());

      expect(find.text('Welcome back'), findsOne);
      expect(find.widgetWithText(AppButton, 'Sign in'), findsOne);
      expect(find.byType(AppNavBar), findsNothing);
    });

    testWidgets('offers Google when it initialised', (tester) async {
      await _pumpApp(tester, session: const Unauthenticated());
      expect(find.text('Continue with Google'), findsOne);
    });

    testWidgets('hides Google when it did not initialise', (tester) async {
      // A missing SHA-1 fingerprint is common. Email sign-in still works, so
      // the button must be hidden rather than offered and guaranteed to fail.
      await _pumpApp(
        tester,
        session: const Unauthenticated(),
        googleSignInReady: false,
      );
      expect(find.text('Continue with Google'), findsNothing);
    });

    testWidgets('validates the form before submitting', (tester) async {
      await _pumpApp(tester, session: const Unauthenticated());

      await tester.tap(find.widgetWithText(AppButton, 'Sign in'));
      await tester.pumpAndSettle();

      expect(find.text('Enter your email address.'), findsOne);
      expect(find.text('Enter your password.'), findsOne);
    });
  });

  group('signed in without a profile document', () {
    testWidgets('is sent to onboarding, not the app', (tester) async {
      await _pumpApp(tester);

      expect(find.text('A few details'), findsOne);
      expect(find.text('Skip for now'), findsOne);
      expect(find.byType(AppNavBar), findsNothing);
    });

    testWidgets('prefills the name from the auth identity', (tester) async {
      await _pumpApp(tester);

      expect(_textFieldFor(tester, 'Name').controller?.text, 'Emily Stone');
    });

    testWidgets('suggests a water goal from the weight typed', (tester) async {
      await _pumpApp(tester);

      await tester.enterText(find.byType(TextField).at(2), '70');
      await tester.pumpAndSettle();

      // 70 kg * 35 ml = 2450
      expect(_textFieldFor(tester, 'Water goal').controller?.text, '2450');
    });
  });

  group('while the session is unknown', () {
    testWidgets('shows the splash screen', (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseBootstrapProvider.overrideWithValue(
              const FirebaseBootstrap(googleSignInReady: true),
            ),
            // Never emits, so the session stays unknown.
            sessionProvider.overrideWith((ref) => const Stream.empty()),
            userProfileProvider.overrideWith((ref) => const Stream.empty()),
          ],
          retry: (retryCount, error) => null,
          child: const FitStreakApp(),
        ),
      );
      await tester.pump();

      expect(find.text('FitStreak'), findsOne);
      // Loading is a shimmer, never a spinner.
      expect(find.byType(ShimmerScope), findsOne);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
