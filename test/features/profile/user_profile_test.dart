import 'package:fitstreak/core/config/app_config.dart';
import 'package:fitstreak/features/profile/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UserProfile profile({double? weightKg, double? heightCm}) => UserProfile(
        uid: 'u1',
        name: 'Emily',
        email: 'emily@example.com',
        stepGoal: 10000,
        waterGoalMl: 2500,
        onboardingComplete: true,
        weightKg: weightKg,
        heightCm: heightCm,
      );

  group('stride', () {
    test('is derived from height', () {
      expect(
        profile(heightCm: 170).strideCm,
        closeTo(170 * AppConfig.strideToHeightRatio, 0.001),
      );
    });

    test('falls back when height is unknown', () {
      // A Google sign-in gives us no height, and distance still has to work.
      expect(profile().strideCm, AppConfig.fallbackStrideCm);
    });
  });

  group('bmi', () {
    test('is null unless both weight and height are known', () {
      expect(profile().bmi, isNull);
      expect(profile(weightKg: 70).bmi, isNull);
      expect(profile(heightCm: 170).bmi, isNull);
    });

    test('computes the standard formula', () {
      // 70 / 1.70^2 = 24.22
      expect(profile(weightKg: 70, heightCm: 170).bmi, closeTo(24.22, 0.01));
    });

    test('does not divide by zero on a nonsense height', () {
      expect(profile(weightKg: 70, heightCm: 0).bmi, isNull);
    });

    test('categories follow the WHO bands at their boundaries', () {
      String? categoryFor(double bmi) {
        // Pick a weight that produces this BMI at 2 m tall: w = bmi * 4.
        return profile(weightKg: bmi * 4, heightCm: 200).bmiCategory;
      }

      expect(categoryFor(18.4), 'Underweight');
      expect(categoryFor(18.5), 'Healthy');
      expect(categoryFor(24.9), 'Healthy');
      expect(categoryFor(25), 'Overweight');
      expect(categoryFor(29.9), 'Overweight');
      expect(categoryFor(30), 'Obese');
    });
  });

  group('suggestedWaterGoalMl', () {
    test('uses 35 ml per kg, rounded to the nearest 50', () {
      // 70 * 35 = 2450
      expect(UserProfile.suggestedWaterGoalMl(70), 2450);
      // 68 * 35 = 2380 -> 2400
      expect(UserProfile.suggestedWaterGoalMl(68), 2400);
    });

    test('falls back when weight is unknown', () {
      expect(
        UserProfile.suggestedWaterGoalMl(null),
        AppConfig.fallbackWaterGoalMl,
      );
    });

    test('clamps so an extreme weight cannot produce an absurd goal', () {
      expect(UserProfile.suggestedWaterGoalMl(20), 1000);
      expect(UserProfile.suggestedWaterGoalMl(300), 5000);
    });

    test('always lands on a tidy multiple of 50', () {
      for (var kg = 20.0; kg <= 300; kg += 1.3) {
        expect(UserProfile.suggestedWaterGoalMl(kg) % 50, 0, reason: '$kg kg');
      }
    });
  });

  group('draft', () {
    test('starts not onboarded, with default goals', () {
      final draft = UserProfile.draft(
        uid: 'u1',
        name: 'Emily',
        email: 'emily@example.com',
        timezone: 'Asia/Karachi',
      );

      expect(draft.onboardingComplete, isFalse);
      expect(draft.stepGoal, AppConfig.defaultStepGoal);
      expect(draft.waterGoalMl, AppConfig.fallbackWaterGoalMl);
      expect(draft.createdAt, isNull);
      expect(draft.timezone, 'Asia/Karachi');
    });
  });

  group('copyWith', () {
    test('keeps identity fields and changes only what was passed', () {
      final original = profile(weightKg: 70, heightCm: 170);
      final updated = original.copyWith(stepGoal: 12000);

      expect(updated.stepGoal, 12000);
      expect(updated.uid, original.uid);
      expect(updated.email, original.email);
      expect(updated.weightKg, 70);
      expect(updated.heightCm, 170);
    });

    test('an unchanged copy equals the original', () {
      final original = profile(weightKg: 70, heightCm: 170);
      expect(original.copyWith(), original);
      expect(original.copyWith().hashCode, original.hashCode);
    });
  });

  group('gender storage', () {
    test('round-trips through its stored string', () {
      for (final gender in Gender.values) {
        expect(Gender.fromStorage(gender.storageValue), gender);
      }
    });

    test('degrades to null for missing or unknown values', () {
      // An old or hand-edited document must load, not crash.
      expect(Gender.fromStorage(null), isNull);
      expect(Gender.fromStorage('other'), isNull);
      expect(Gender.fromStorage(3), isNull);
    });
  });
}
