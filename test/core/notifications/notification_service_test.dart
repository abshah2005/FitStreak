import 'package:fitstreak/core/notifications/notification_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('waterSlots', () {
    test('steps through the window at the given interval', () {
      final slots = NotificationService.waterSlots(
        intervalMinutes: 120,
        startHour: 8,
        endHour: 22,
      );
      expect(slots, [
        (8, 0),
        (10, 0),
        (12, 0),
        (14, 0),
        (16, 0),
        (18, 0),
        (20, 0),
        (22, 0),
      ]);
    });

    test('an interval that does not divide the window evenly stops at the last slot before the end', () {
      final slots = NotificationService.waterSlots(
        intervalMinutes: 90,
        startHour: 9,
        endHour: 12,
      );
      // 9:00, 10:30, 12:00 — next would be 13:30, past the window.
      expect(slots, [(9, 0), (10, 30), (12, 0)]);
    });

    test('a single-hour window still produces its one slot', () {
      final slots = NotificationService.waterSlots(
        intervalMinutes: 60,
        startHour: 8,
        endHour: 8,
      );
      expect(slots, [(8, 0)]);
    });
  });
}
