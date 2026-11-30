import 'package:flutter/material.dart';

/// A fixed palette rather than a colour picker: every value here has to
/// survive a round-trip through Firestore as a plain `int`, and an open
/// colour wheel would make habit cards accumulate hues nobody can tell
/// apart in a list.
const List<Color> habitColorPalette = [
  Color(0xFF7B4DFF),
  Color(0xFFE8710A),
  Color(0xFF1A73E8),
  Color(0xFF00BFA5),
  Color(0xFFF4511E),
  Color(0xFFD81B60),
  Color(0xFF43A047),
  Color(0xFF6D4C41),
];

/// Icon choices stored as a short key, not an `IconData`, because `IconData`
/// is not a const-safe Firestore value across icon font versions. Mirrors
/// `Gender`'s "store the key, map it in the UI" approach.
const Map<String, IconData> habitIconChoices = {
  'checklist': Icons.checklist_rounded,
  'book': Icons.menu_book_rounded,
  'bed': Icons.bedtime_rounded,
  'medication': Icons.medication_rounded,
  'fitness': Icons.fitness_center_rounded,
  'meditation': Icons.self_improvement_rounded,
  'pray': Icons.volunteer_activism_rounded,
  'food': Icons.restaurant_rounded,
};

IconData habitIconFor(String key) => habitIconChoices[key] ?? Icons.checklist_rounded;

/// A user-defined habit, from `users/{uid}/habits/{habitId}`.
///
/// Only daily frequency is supported for now — the schema's `frequency`
/// field is a plain string so a weekly/custom cadence can be added later
/// without a migration, but nothing in this phase reads anything but
/// `'daily'`.
@immutable
final class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.colorValue,
    required this.targetValue,
    required this.unit,
    required this.isActive,
    this.reminderHour,
    this.reminderMinute,
    this.createdAt,
    this.archivedAt,
  });

  final String id;
  final String title;
  final String iconKey;
  final int colorValue;
  final int targetValue;
  final String unit;
  final bool isActive;

  /// Both null, or both set — there is no reminder without a time.
  final int? reminderHour;
  final int? reminderMinute;

  final DateTime? createdAt;
  final DateTime? archivedAt;

  Color get color => Color(colorValue);
  IconData get icon => habitIconFor(iconKey);
  bool get hasReminder => reminderHour != null && reminderMinute != null;

  Habit copyWith({
    String? title,
    String? iconKey,
    int? colorValue,
    int? targetValue,
    String? unit,
    bool? isActive,
    int? reminderHour,
    int? reminderMinute,
    bool clearReminder = false,
  }) =>
      Habit(
        id: id,
        title: title ?? this.title,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        targetValue: targetValue ?? this.targetValue,
        unit: unit ?? this.unit,
        isActive: isActive ?? this.isActive,
        reminderHour: clearReminder ? null : (reminderHour ?? this.reminderHour),
        reminderMinute: clearReminder ? null : (reminderMinute ?? this.reminderMinute),
        createdAt: createdAt,
        archivedAt: archivedAt,
      );

  @override
  bool operator ==(Object other) =>
      other is Habit &&
      other.id == id &&
      other.title == title &&
      other.iconKey == iconKey &&
      other.colorValue == colorValue &&
      other.targetValue == targetValue &&
      other.unit == unit &&
      other.isActive == isActive &&
      other.reminderHour == reminderHour &&
      other.reminderMinute == reminderMinute &&
      other.createdAt == createdAt &&
      other.archivedAt == archivedAt;

  @override
  int get hashCode => Object.hash(
        id,
        title,
        iconKey,
        colorValue,
        targetValue,
        unit,
        isActive,
        reminderHour,
        reminderMinute,
        createdAt,
        archivedAt,
      );
}
