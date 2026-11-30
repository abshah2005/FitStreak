import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/firebase/firestore_refs.dart';

/// The `users/{uid}` document exactly as Firestore stores it.
///
/// Mirrors the wire format and nothing else: raw types, no enums, no derived
/// values. [UserProfileMapper] turns it into the app's model.
class UserProfileDto {
  const UserProfileDto({
    required this.uid,
    required this.name,
    required this.email,
    required this.onboardingComplete,
    this.photoUrl,
    this.age,
    this.weightKg,
    this.heightCm,
    this.gender,
    this.stepGoal,
    this.waterGoalMl,
    this.timezone,
    this.createdAt,
    this.reminderSettings,
  });

  /// Reads a document body defensively: every field may be missing, and a
  /// document written by an older build of the app must still load.
  ///
  /// Takes the raw map and the ID rather than a `DocumentSnapshot`, for two
  /// reasons: the DTO has no business knowing about Firestore's snapshot
  /// types, and `DocumentSnapshot` is sealed so it cannot be mocked in a
  /// test.
  ///
  /// Note every number goes through `as num?` and then `.toInt()` /
  /// `.toDouble()`. This is not stylistic. Firestore stores a whole number
  /// as an integer even if the app wrote a double, so a user weighing
  /// exactly 70 kg comes back as `int 70` and `data['weightKg'] as double?`
  /// throws a TypeError that only ever reproduces for round weights.
  factory UserProfileDto.fromJson(Json? body, {required String uid}) {
    final data = body ?? const <String, dynamic>{};
    return UserProfileDto(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      age: (data['age'] as num?)?.toInt(),
      weightKg: (data['weightKg'] as num?)?.toDouble(),
      heightCm: (data['heightCm'] as num?)?.toDouble(),
      gender: data['gender'] as String?,
      stepGoal: (data['stepGoal'] as num?)?.toInt(),
      waterGoalMl: (data['waterGoalMl'] as num?)?.toInt(),
      timezone: data['timezone'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      onboardingComplete: data['onboardingComplete'] as bool? ?? false,
      reminderSettings: data['reminderSettings'] as Json?,
    );
  }

  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final int? age;
  final double? weightKg;
  final double? heightCm;

  /// Raw stored string, e.g. `'female'`. Mapped to the `Gender` enum later.
  final String? gender;

  final int? stepGoal;
  final int? waterGoalMl;
  final String? timezone;
  final DateTime? createdAt;
  final bool onboardingComplete;

  /// Raw nested map, exactly as stored. Mapped to `ReminderSettings` later,
  /// same split as `gender`.
  final Json? reminderSettings;

  /// Body for a `set(..., SetOptions(merge: true))` write.
  ///
  /// `uid` is not included: it is the document ID, and storing it twice
  /// invites the two copies to disagree.
  ///
  /// `createdAt` is written only when the model does not have one yet, so
  /// repeated saves cannot keep resetting the account's creation time.
  Json toFirestore() => <String, dynamic>{
        'name': name,
        'email': email,
        if (photoUrl != null) 'photoUrl': photoUrl,
        if (age != null) 'age': age,
        if (weightKg != null) 'weightKg': weightKg,
        if (heightCm != null) 'heightCm': heightCm,
        if (gender != null) 'gender': gender,
        if (stepGoal != null) 'stepGoal': stepGoal,
        if (waterGoalMl != null) 'waterGoalMl': waterGoalMl,
        if (timezone != null) 'timezone': timezone,
        if (reminderSettings != null) 'reminderSettings': reminderSettings,
        'onboardingComplete': onboardingComplete,
        if (createdAt == null) 'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
