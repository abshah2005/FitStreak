import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../auth/auth.dart';
import '../data/profile_repository.dart';
import '../models/user_profile.dart';

/// Profile screen ViewModel. It has one action (sign out), so it's a class.
///
/// Sign-out itself belongs to the SessionController (app-wide state). This
/// ViewModel just forwards to it. The screen never talks to the session
/// directly, so the screen stays simple and the flow stays testable.
class ProfileViewModel extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() async {
    final result = await ref.read(profileRepositoryProvider).getMyProfile();
    return result.getOrThrow();
  }

  Future<void> signOut() =>
      ref.read(sessionControllerProvider.notifier).signOut();
}

final profileViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProfileViewModel, UserProfile>(ProfileViewModel.new);
