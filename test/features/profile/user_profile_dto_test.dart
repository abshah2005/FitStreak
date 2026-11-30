import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitstreak/core/config/app_config.dart';
import 'package:fitstreak/features/profile/data/dto/user_profile_dto.dart';
import 'package:fitstreak/features/profile/data/mappers/user_profile_mapper.dart';
import 'package:fitstreak/features/profile/profile.dart';
import 'package:flutter_test/flutter_test.dart';

/// The DTO takes a plain map and an ID, so these tests need no Firestore and
/// no mocks at all.
UserProfileDto parse(Map<String, dynamic>? body, {String id = 'u1'}) =>
    UserProfileDto.fromJson(body, uid: id);

void main() {
  group('reading numbers from Firestore', () {
    test('a whole-number weight stored as an int still parses', () {
      // THE classic Firestore bug. Firestore stores a whole number as an
      // integer even if the app wrote a double, so a user weighing exactly
      // 70 kg comes back as `int 70`. `data['weightKg'] as double?` throws a
      // TypeError that only ever reproduces for round weights.
      final dto = parse({'weightKg': 70, 'heightCm': 170});

      expect(dto.weightKg, 70.0);
      expect(dto.weightKg, isA<double>());
      expect(dto.heightCm, 170.0);
    });

    test('a fractional weight stored as a double parses too', () {
      final dto = parse({'weightKg': 70.5});
      expect(dto.weightKg, 70.5);
    });

    test('an age stored as a double is narrowed to an int', () {
      final dto = parse({'age': 25.0});
      expect(dto.age, 25);
      expect(dto.age, isA<int>());
    });

    test('goals stored as doubles are narrowed too', () {
      final dto = parse({'stepGoal': 10000.0, 'waterGoalMl': 2500.0});
      expect(dto.stepGoal, 10000);
      expect(dto.waterGoalMl, 2500);
    });
  });

  group('missing and malformed documents', () {
    test('an empty document produces a usable DTO', () {
      final dto = parse(const {});

      expect(dto.uid, 'u1');
      expect(dto.name, '');
      expect(dto.email, '');
      expect(dto.onboardingComplete, isFalse);
      expect(dto.weightKg, isNull);
      expect(dto.age, isNull);
    });

    test('a null body does not throw', () {
      final dto = parse(null);
      expect(dto.uid, 'u1');
      expect(dto.onboardingComplete, isFalse);
    });

    test('uid comes from the document ID, not a stored field', () {
      // Storing it twice invites the two copies to disagree.
      final dto = parse({'uid': 'someone-else'}, id: 'u1');
      expect(dto.uid, 'u1');
    });

    test('a Timestamp createdAt becomes a DateTime', () {
      final when = DateTime.utc(2026, 3, 7, 10, 30);
      final dto = parse({'createdAt': Timestamp.fromDate(when)});
      expect(dto.createdAt?.toUtc(), when);
    });

    test('a pending server timestamp reads as null', () {
      // Immediately after a write, serverTimestamp() has not resolved yet.
      final dto = parse({'createdAt': null});
      expect(dto.createdAt, isNull);
    });
  });

  group('mapping to the model', () {
    test('fills in default goals when the document has none', () {
      final profile = parse({'name': 'Emily', 'email': 'emily@example.com'}).toModel();

      expect(profile.stepGoal, AppConfig.defaultStepGoal);
      expect(profile.waterGoalMl, AppConfig.fallbackWaterGoalMl);
    });

    test('derives the water goal from weight when the goal is absent', () {
      final profile =
          parse({'weightKg': 70}).toModel();
      expect(profile.waterGoalMl, UserProfile.suggestedWaterGoalMl(70));
    });

    test('parses gender and leaves an unknown value null', () {
      expect(
        parse({'gender': 'female'}).toModel().gender,
        Gender.female,
      );
      expect(
        parse({'gender': 'wat'}).toModel().gender,
        isNull,
      );
    });
  });

  group('writing', () {
    test('omits uid and skips fields that are not set', () {
      final body = UserProfile.draft(
        uid: 'u1',
        name: 'Emily',
        email: 'emily@example.com',
        timezone: 'Asia/Karachi',
      ).toDto().toFirestore();

      expect(body.containsKey('uid'), isFalse);
      expect(body.containsKey('age'), isFalse);
      expect(body.containsKey('weightKg'), isFalse);
      expect(body['name'], 'Emily');
      expect(body['timezone'], 'Asia/Karachi');
      expect(body['onboardingComplete'], false);
    });

    test('sets createdAt only on a document that does not have one', () {
      final newProfile = UserProfile.draft(
        uid: 'u1',
        name: 'Emily',
        email: 'e@x.com',
        timezone: 'UTC',
      );
      expect(newProfile.toDto().toFirestore().containsKey('createdAt'), isTrue);

      // Otherwise every later save would reset the account's creation time.
      final existing = UserProfile(
        uid: 'u1',
        name: 'Emily',
        email: 'e@x.com',
        stepGoal: 10000,
        waterGoalMl: 2500,
        onboardingComplete: true,
        createdAt: DateTime.utc(2026, 1, 1),
      );
      expect(existing.toDto().toFirestore().containsKey('createdAt'), isFalse);
    });

    test('always stamps updatedAt', () {
      final body = UserProfile.draft(
        uid: 'u1',
        name: 'Emily',
        email: 'e@x.com',
        timezone: 'UTC',
      ).toDto().toFirestore();
      expect(body['updatedAt'], isA<FieldValue>());
    });

    test('survives a round trip through Firestore and back', () {
      final original = UserProfile(
        uid: 'u1',
        name: 'Emily',
        email: 'emily@example.com',
        age: 25,
        weightKg: 70,
        heightCm: 170,
        gender: Gender.female,
        stepGoal: 12000,
        waterGoalMl: 2450,
        timezone: 'Asia/Karachi',
        onboardingComplete: true,
        createdAt: DateTime.utc(2026, 1, 1),
      );

      // Simulate the server dropping the FieldValue sentinels and returning
      // the stored createdAt.
      final written = Map<String, dynamic>.from(original.toDto().toFirestore())
        ..remove('updatedAt')
        ..['createdAt'] = Timestamp.fromDate(original.createdAt!);

      final restored = parse(written).toModel();

      expect(restored.name, original.name);
      expect(restored.age, original.age);
      expect(restored.weightKg, original.weightKg);
      expect(restored.heightCm, original.heightCm);
      expect(restored.gender, original.gender);
      expect(restored.stepGoal, original.stepGoal);
      expect(restored.waterGoalMl, original.waterGoalMl);
      expect(restored.timezone, original.timezone);
      expect(restored.onboardingComplete, isTrue);
      expect(restored.createdAt?.toUtc(), original.createdAt);
    });
  });
}
