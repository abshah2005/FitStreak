import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/error/result.dart';
import '../../auth/auth.dart';

@immutable
class ProfileActionState {
  const ProfileActionState({this.isSigningOut = false, this.error});

  final bool isSigningOut;
  final AppException? error;

  @override
  bool operator ==(Object other) =>
      other is ProfileActionState &&
      other.isSigningOut == isSigningOut &&
      other.error == error;

  @override
  int get hashCode => Object.hash(isSigningOut, error);
}

class ProfileViewModel extends Notifier<ProfileActionState> {
  @override
  ProfileActionState build() => const ProfileActionState();

  /// Signs out of Firebase and Google.
  ///
  /// No navigation: Firebase emits a null user, `sessionProvider` turns
  /// `Unauthenticated`, and the router sends the user to the login screen —
  /// from whatever screen they happened to be on.
  Future<void> signOut() async {
    if (state.isSigningOut) return;
    state = const ProfileActionState(isSigningOut: true);

    final result = await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;

    switch (result) {
      case Success():
        // Leave `isSigningOut` true. The screen is about to be replaced and
        // flicking the button back to enabled first just looks like a bug.
        break;
      case Failure(:final error):
        state = ProfileActionState(error: error);
    }
  }
}

final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileActionState>(
  ProfileViewModel.new,
  isAutoDispose: true,
);
