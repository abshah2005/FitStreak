/// Public API of the auth feature.
///
/// Other features and `app/` import ONLY this file, never something deeper
/// inside `features/auth/...`. That keeps the feature's internals free to
/// change without breaking anyone.
library;

export 'application/session_providers.dart'
    show currentUserProvider, sessionProvider;
export 'application/session_state.dart';
export 'auth_routes.dart';
export 'data/auth_repository.dart' show authRepositoryProvider;
export 'models/app_user.dart';
export 'presentation/forgot_password/forgot_password_screen.dart'
    show ForgotPasswordScreen;
export 'presentation/login/login_screen.dart' show LoginScreen;
export 'presentation/register/register_screen.dart' show RegisterScreen;
export 'presentation/splash/splash_screen.dart' show SplashScreen;
