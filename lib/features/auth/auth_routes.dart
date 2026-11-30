abstract final class AuthRoutes {
  /// Where the app starts. Shows a spinner while Firebase reports whether
  /// anyone is signed in, then the router sends the user on.
  static const String splash = '/';

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  /// Screens a signed-out user is allowed to see. Everything else redirects
  /// to [login]. Used by the router's redirect rule.
  static const Set<String> publicRoutes = {
    splash,
    login,
    register,
    forgotPassword,
  };
}
