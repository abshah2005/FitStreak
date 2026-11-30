import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/auth.dart';
import '../data/profile_repository.dart';
import '../models/user_profile.dart';

/// The signed-in user's profile document, live.
///
/// Three distinct states the UI has to tell apart:
///
///   - `AsyncLoading`      — still reading (or still waiting for auth)
///   - `AsyncData(null)`   — signed in, but no profile document yet, so
///                           onboarding has not been completed
///   - `AsyncData(profile)`— ready
///
/// App-wide rather than per-screen: the router, the Today screen's goals and
/// the Profile tab all read it, and it should not be re-fetched when the
/// user switches tabs.
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final user = ref.watch(currentUserProvider);

  // Signed out: there is no document to watch. Emitting null rather than
  // staying in loading keeps the router from parking on the splash screen.
  if (user == null) return Stream<UserProfile?>.value(null);

  return ref.watch(profileRepositoryProvider).watch(user.uid);
});
