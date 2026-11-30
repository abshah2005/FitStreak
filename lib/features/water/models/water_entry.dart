import 'package:flutter/foundation.dart';

/// One logged cup, from `users/{uid}/dailyLogs/{day}/waterEntries`.
///
/// Kept separate from the day document's running `waterMl` total so a
/// single tap can be undone without re-deriving the total from a full scan
/// of the day — undo just reverses this entry's amount.
@immutable
final class WaterEntry {
  const WaterEntry({
    required this.id,
    required this.amountMl,
    required this.loggedAt,
  });

  final String id;
  final int amountMl;
  final DateTime loggedAt;

  @override
  bool operator ==(Object other) =>
      other is WaterEntry &&
      other.id == id &&
      other.amountMl == amountMl &&
      other.loggedAt == loggedAt;

  @override
  int get hashCode => Object.hash(id, amountMl, loggedAt);
}
