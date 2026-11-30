import 'package:flutter/foundation.dart';

import '../../../core/config/app_config.dart';
import 'gender.dart';
import 'reminder_settings.dart';

/// The user's Firestore document: body stats, daily goals and settings.
///
/// Distinct from `AppUser`, which is identity from Firebase Auth. They
/// change for different reasons and are written by different parties, so
/// they are separate models.
///
/// Body stats are nullable because a Google sign-in gives us a name and an
/// email but nothing else, and because the user is allowed to skip them. The
/// goals are not nullable: there is always a sensible default.
@immutable
final class UserProfile {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.stepGoal,
    required this.waterGoalMl,
    required this.onboardingComplete,
    this.photoUrl,
    this.age,
    this.weightKg,
    this.heightCm,
    this.gender,
    this.timezone,
    this.createdAt,
    this.reminderSettings = const ReminderSettings(),
  });

  /// A new profile, before onboarding has collected anything.
  ///
  /// Goals start at the generic defaults; once a weight is known,
  /// [suggestedWaterGoalMl] gives a better water target.
  factory UserProfile.draft({
    required String uid,
    required String name,
    required String email,
    required String timezone,
    String? photoUrl,
  }) =>
      UserProfile(
        uid: uid,
        name: name,
        email: email,
        photoUrl: photoUrl,
        timezone: timezone,
        stepGoal: AppConfig.defaultStepGoal,
        waterGoalMl: AppConfig.fallbackWaterGoalMl,
        onboardingComplete: false,
      );

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;

  final int? age;
  final double? weightKg;
  final double? heightCm;
  final Gender? gender;

  final int stepGoal;
  final int waterGoalMl;

  /// IANA zone, e.g. `Asia/Karachi`. Stored so the Express backend rolls a
  /// user's day over at the same moment their phone does. Without it the
  /// server would use UTC and streaks would break for anyone far from it.
  final String? timezone;

  /// Null while a just-created document's server timestamp is still pending.
  final DateTime? createdAt;

  final bool onboardingComplete;

  final ReminderSettings reminderSettings;

  /// Estimated step length, used to turn steps into a distance.
  ///
  /// Derived rather than stored: it is a pure function of height, and
  /// storing it would mean two fields that can disagree after an edit.
  double get strideCm => heightCm == null
      ? AppConfig.fallbackStrideCm
      : heightCm! * AppConfig.strideToHeightRatio;

  /// Null unless both weight and height are known.
  double? get bmi {
    final weight = weightKg;
    final height = heightCm;
    if (weight == null || height == null || height <= 0) return null;
    final metres = height / 100;
    return weight / (metres * metres);
  }

  /// The standard WHO bands. Null when [bmi] is null.
  String? get bmiCategory {
    final value = bmi;
    if (value == null) return null;
    if (value < 18.5) return 'Underweight';
    if (value < 25) return 'Healthy';
    if (value < 30) return 'Overweight';
    return 'Obese';
  }

  /// Water target from body weight, rounded to a tidy number.
  ///
  /// 35 ml per kg is the common rule of thumb, and it is a *suggestion* —
  /// the user can always override it. Clamped so an extreme weight cannot
  /// produce an absurd goal.
  static int suggestedWaterGoalMl(double? weightKg) {
    if (weightKg == null) return AppConfig.fallbackWaterGoalMl;
    final raw = weightKg * AppConfig.waterMlPerKg;
    final rounded = (raw / 50).round() * 50;
    return rounded.clamp(1000, 5000);
  }

  UserProfile copyWith({
    String? name,
    String? photoUrl,
    int? age,
    double? weightKg,
    double? heightCm,
    Gender? gender,
    int? stepGoal,
    int? waterGoalMl,
    String? timezone,
    bool? onboardingComplete,
    ReminderSettings? reminderSettings,
  }) =>
      UserProfile(
        uid: uid,
        email: email,
        createdAt: createdAt,
        name: name ?? this.name,
        photoUrl: photoUrl ?? this.photoUrl,
        age: age ?? this.age,
        weightKg: weightKg ?? this.weightKg,
        heightCm: heightCm ?? this.heightCm,
        gender: gender ?? this.gender,
        stepGoal: stepGoal ?? this.stepGoal,
        waterGoalMl: waterGoalMl ?? this.waterGoalMl,
        timezone: timezone ?? this.timezone,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
        reminderSettings: reminderSettings ?? this.reminderSettings,
      );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.uid == uid &&
      other.name == name &&
      other.email == email &&
      other.photoUrl == photoUrl &&
      other.age == age &&
      other.weightKg == weightKg &&
      other.heightCm == heightCm &&
      other.gender == gender &&
      other.stepGoal == stepGoal &&
      other.waterGoalMl == waterGoalMl &&
      other.timezone == timezone &&
      other.createdAt == createdAt &&
      other.onboardingComplete == onboardingComplete &&
      other.reminderSettings == reminderSettings;

  @override
  int get hashCode => Object.hash(
        uid,
        name,
        email,
        photoUrl,
        age,
        weightKg,
        heightCm,
        gender,
        stepGoal,
        waterGoalMl,
        timezone,
        createdAt,
        onboardingComplete,
        reminderSettings,
      );

  @override
  String toString() =>
      'UserProfile($uid, onboardingComplete: $onboardingComplete)';
}
