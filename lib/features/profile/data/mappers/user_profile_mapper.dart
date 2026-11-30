import '../../../../core/config/app_config.dart';
import '../../models/gender.dart';
import '../../models/user_profile.dart';
import '../dto/user_profile_dto.dart';

extension UserProfileMapper on UserProfileDto {
  /// Fills in defaults for goals so the rest of the app never has to handle
  /// a null target. A document written before goals existed, or one where
  /// the user skipped that step, still produces a usable profile.
  UserProfile toModel() => UserProfile(
        uid: uid,
        name: name,
        email: email,
        photoUrl: photoUrl,
        age: age,
        weightKg: weightKg,
        heightCm: heightCm,
        gender: Gender.fromStorage(gender),
        stepGoal: stepGoal ?? AppConfig.defaultStepGoal,
        waterGoalMl:
            waterGoalMl ?? UserProfile.suggestedWaterGoalMl(weightKg),
        timezone: timezone,
        createdAt: createdAt,
        onboardingComplete: onboardingComplete,
      );
}

extension UserProfileToDto on UserProfile {
  UserProfileDto toDto() => UserProfileDto(
        uid: uid,
        name: name,
        email: email,
        photoUrl: photoUrl,
        age: age,
        weightKg: weightKg,
        heightCm: heightCm,
        gender: gender?.storageValue,
        stepGoal: stepGoal,
        waterGoalMl: waterGoalMl,
        timezone: timezone,
        createdAt: createdAt,
        onboardingComplete: onboardingComplete,
      );
}
