/// Public API of the auth feature.
///
/// Other features import ONLY this file, never something deep inside
/// `features/auth/...`. That keeps the feature's internals free to change.
library;

export 'application/session_controller.dart'
    show SessionController, currentUserProvider, sessionControllerProvider;
export 'application/session_state.dart';
export 'auth_routes.dart';
export 'models/user.dart';
export 'presentation/login/login_screen.dart' show LoginScreen;
export 'presentation/splash/splash_screen.dart' show SplashScreen;
