abstract final class ProfileRoutes {
  static const String profile = '/profile';

  /// Child of [profile]. Pushed, so it has a back button.
  static const String editSegment = 'edit';
  static const String edit = '$profile/$editSegment';

  /// First-run form, shown when a signed-in user has no profile document
  /// yet. Outside the tab shell: there is nothing to navigate to until it
  /// is done.
  static const String onboarding = '/onboarding';
}
