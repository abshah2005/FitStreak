import 'package:fitstreak/features/steps/models/step_math.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('distanceMeters', () {
    test('steps times stride, converted cm to m', () {
      // 1000 steps * 80cm stride = 80000cm = 800m
      expect(StepMath.distanceMeters(1000, 80), 800);
    });

    test('zero steps is zero distance', () {
      expect(StepMath.distanceMeters(0, 75), 0);
    });
  });

  group('calories', () {
    test('matches the 0.57 kcal/kg/km approximation', () {
      // 2km at 70kg: 0.57 * 70 * 2 = 79.8
      expect(StepMath.calories(2000, 70), closeTo(79.8, 0.001));
    });

    test('zero distance burns zero calories', () {
      expect(StepMath.calories(0, 70), 0);
    });
  });
}
