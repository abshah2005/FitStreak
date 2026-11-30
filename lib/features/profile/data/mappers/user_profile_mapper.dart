import '../../../../core/config/app_config.dart';
import '../../models/gender.dart';
import '../../models/reminder_settings.dart';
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
        reminderSettings: _reminderSettingsFromJson(reminderSettings),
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
        reminderSettings: reminderSettings.toJson(),
      );
}

ReminderSettings _reminderSettingsFromJson(Map<String, dynamic>? data) {
  if (data == null) return const ReminderSettings();
  return ReminderSettings(
    waterRemindersEnabled: data['waterRemindersEnabled'] as bool? ?? false,
    waterIntervalMinutes: (data['waterIntervalMinutes'] as num?)?.toInt() ?? 120,
    waterStartHour: (data['waterStartHour'] as num?)?.toInt() ?? 8,
    waterEndHour: (data['waterEndHour'] as num?)?.toInt() ?? 22,
  );
}

extension on ReminderSettings {
  Map<String, dynamic> toJson() => <String, dynamic>{
        'waterRemindersEnabled': waterRemindersEnabled,
        'waterIntervalMinutes': waterIntervalMinutes,
        'waterStartHour': waterStartHour,
        'waterEndHour': waterEndHour,
      };
}
