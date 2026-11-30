abstract final class HabitsRoutes {
  static const String list = '/habits';

  /// Child of [list]. `'$list/$editSegment'` creates, with `?id=` to edit.
  static const String editSegment = 'edit';
}
