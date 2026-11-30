abstract final class HabitsRoutes {
  static const String list = '/habits';

  /// Child of [list]. The habit to edit is passed as the route's `extra`
  /// (a `Habit`), not a query parameter — it is always reached by tapping a
  /// row already loaded in memory, never by a deep link. Pushed with no
  /// `extra` to create.
  static const String editSegment = 'edit';
  static const String edit = '$list/$editSegment';
}
