import 'package:fitstreak/core/validation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('email', () {
    test('accepts ordinary addresses', () {
      for (final value in [
        'emily@example.com',
        'a.b+tag@sub.domain.co.uk',
        '  spaced@example.com  ',
      ]) {
        expect(Validators.email(value), isNull, reason: value);
      }
    });

    test('rejects empty and malformed', () {
      for (final value in [
        null,
        '',
        '   ',
        'emily',
        'emily@',
        '@example.com',
        'emily@example',
        'emily example@test.com',
      ]) {
        expect(Validators.email(value), isNotNull, reason: '$value');
      }
    });
  });

  group('password', () {
    test('needs six characters on sign up', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
    });

    test('login only needs it to be non-empty', () {
      // An account created before a stricter rule must still be able to
      // sign in, so the login field does not apply the length check.
      expect(Validators.loginPassword('abc'), isNull);
      expect(Validators.loginPassword(''), isNotNull);
    });

    test('confirmation must match exactly', () {
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
      expect(Validators.confirmPassword('secret1', 'secret2'), isNotNull);
      expect(Validators.confirmPassword('', 'secret1'), isNotNull);
    });
  });

  group('body stats', () {
    test('age accepts a plausible range', () {
      expect(Validators.age('25'), isNull);
      expect(Validators.age('5'), isNull);
      expect(Validators.age('120'), isNull);
      expect(Validators.age('4'), isNotNull);
      expect(Validators.age('121'), isNotNull);
      expect(Validators.age('25.5'), isNotNull);
      expect(Validators.age('abc'), isNotNull);
    });

    test('weight accepts decimals and both separators', () {
      expect(Validators.weightKg('70'), isNull);
      expect(Validators.weightKg('70.5'), isNull);
      // A comma decimal separator is what many locales' keyboards produce.
      expect(Validators.weightKg('70,5'), isNull);
      expect(Validators.weightKg('19'), isNotNull);
      expect(Validators.weightKg('301'), isNotNull);
    });

    test('height accepts a plausible range', () {
      expect(Validators.heightCm('175'), isNull);
      expect(Validators.heightCm('79'), isNotNull);
      expect(Validators.heightCm('251'), isNotNull);
    });
  });

  group('goal', () {
    test('respects the bounds it is given', () {
      expect(Validators.goal('10000', min: 500, max: 100000), isNull);
      expect(Validators.goal('499', min: 500, max: 100000), isNotNull);
      expect(Validators.goal('100001', min: 500, max: 100000), isNotNull);
      expect(Validators.goal('', min: 500, max: 100000), isNotNull);
    });
  });

  group('waterAmountMl', () {
    test('accepts a single cup-sized amount', () {
      expect(Validators.waterAmountMl('250'), isNull);
      expect(Validators.waterAmountMl('5000'), isNull);
    });

    test('rejects zero, negative and absurdly large amounts', () {
      expect(Validators.waterAmountMl('0'), isNotNull);
      expect(Validators.waterAmountMl('5001'), isNotNull);
      expect(Validators.waterAmountMl(''), isNotNull);
      expect(Validators.waterAmountMl('abc'), isNotNull);
    });
  });

  group('optional', () {
    test('lets an empty value through', () {
      final check = Validators.optional(Validators.weightKg);
      expect(check(null), isNull);
      expect(check(''), isNull);
      expect(check('   '), isNull);
    });

    test('still rejects a present but invalid value', () {
      final check = Validators.optional(Validators.weightKg);
      expect(check('700'), isNotNull);
      expect(check('abc'), isNotNull);
      expect(check('70'), isNull);
    });
  });

  group('name', () {
    test('needs at least two characters', () {
      expect(Validators.name('Jo'), isNull);
      expect(Validators.name('  Emily  '), isNull);
      expect(Validators.name('J'), isNotNull);
      expect(Validators.name(''), isNotNull);
      expect(Validators.name(null), isNotNull);
    });
  });
}
