import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/error/app_exception.dart';
import '../../../../core/error/result.dart';
import '../../../auth/auth.dart';
import '../../application/user_profile_providers.dart';
import '../../data/profile_repository.dart';
import '../../models/gender.dart';
import '../../models/user_profile.dart';

@immutable
class ProfileFormState {
  const ProfileFormState({
    this.isSubmitting = false,
    this.error,
    this.savedAt,
  });

  final bool isSubmitting;
  final AppException? error;

  /// Bumped on every successful save. The edit screen watches this to know
  /// when to pop; a plain bool would not fire twice if the user saved, came
  /// back and saved again.
  final DateTime? savedAt;

  @override
  bool operator ==(Object other) =>
      other is ProfileFormState &&
      other.isSubmitting == isSubmitting &&
      other.error == error &&
      other.savedAt == savedAt;

  @override
  int get hashCode => Object.hash(isSubmitting, error, savedAt);
}

/// Backs both the first-run onboarding form and the "edit profile" form.
/// They collect the same fields and write the same document, so they share
/// one ViewModel.
class ProfileFormViewModel extends Notifier<ProfileFormState> {
  @override
  ProfileFormState build() => const ProfileFormState();

  void clearError() {
    if (state.error != null) state = const ProfileFormState();
  }

  /// Writes the profile document and marks onboarding done.
  ///
  /// No navigation here on purpose. For the onboarding case, saving makes
  /// [userProfileProvider] emit a profile whose `onboardingComplete` is
  /// true, the router's redirect sees it, and the user lands on Today. One
  /// place decides where the user is, as everywhere else in this app.
  Future<void> submit({
    required String name,
    int? age,
    double? weightKg,
    double? heightCm,
    Gender? gender,
    required int stepGoal,
    required int waterGoalMl,
  }) async {
    if (state.isSubmitting) return;

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    state = const ProfileFormState(isSubmitting: true);

    // Build on the existing document when there is one, so editing one
    // field cannot drop the others and a half-finished onboarding that the
    // user came back to keeps what it had.
    final base = ref.read(userProfileProvider).value ??
        UserProfile.draft(
          uid: user.uid,
          name: user.friendlyName,
          email: user.email,
          photoUrl: user.photoUrl,
          // tz.local was set in main(). Stored so the backend rolls the
          // user's day over at the same moment their phone does.
          timezone: tz.local.name,
        );

    final profile = base.copyWith(
      name: name,
      age: age,
      weightKg: weightKg,
      heightCm: heightCm,
      gender: gender,
      stepGoal: stepGoal,
      waterGoalMl: waterGoalMl,
      timezone: tz.local.name,
      onboardingComplete: true,
    );

    final result = await ref.read(profileRepositoryProvider).save(profile);
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        state = ProfileFormState(savedAt: DateTime.now());
      case Failure(:final error):
        state = ProfileFormState(error: error);
    }
  }
}

final profileFormViewModelProvider =
    NotifierProvider<ProfileFormViewModel, ProfileFormState>(
  ProfileFormViewModel.new,
  isAutoDispose: true,
);
