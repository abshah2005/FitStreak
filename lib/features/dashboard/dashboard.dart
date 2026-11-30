/// Public API of the dashboard feature.
///
/// Other features and `app/` import only this file, never something deeper
/// inside `features/dashboard/`.
library;

export 'dashboard_routes.dart';
export 'presentation/progress_screen.dart' show ProgressScreen;
export 'presentation/today_screen.dart' show TodayScreen;
