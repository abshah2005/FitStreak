abstract final class HabitsRoutes {
  static const String list = '/habits';

  /// Child of [list]. The habit to edit is passed as the route's `extra`
  /// (a `Habit`), not a query parameter — it is always reached by tapping a
  /// row already loaded in memory, never by a deep link. Pushed with no
  /// `extra` to create.
  static const String editSegment = 'edit';
  static const String edit = '$list/$editSegment';

  /// Child of [list]. The habit's detail screen, reached by tapping a row;
  /// the row's icon and the detail's icon share a `Hero` tag, so the same
  /// object flies between the two. Like [edit], the habit travels as
  /// `extra` because this is only ever reached from a loaded list.
  static const String detailSegment = 'detail';
  static const String detail = '$list/$detailSegment';

  /// The `Hero` tag for a habit's icon. Must be identical on the list row
  /// and the detail screen, and unique per habit, or two rows would try to
  /// fly to the same place.
  static String heroTagFor(String habitId) => 'habit-icon-$habitId';
}
