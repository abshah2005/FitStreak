import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitstreak/core/error/app_exception.dart';
import 'package:fitstreak/core/error/result.dart';
import 'package:fitstreak/features/auth/data/auth_api.dart';
import 'package:fitstreak/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthApi extends Mock implements AuthApi {}

class _MockUser extends Mock implements User {}

/// Tests the repository's two jobs — mapping to app models, and turning
/// every failure into a safe [AppException] — with [AuthApi] mocked, so no
/// Firebase is involved.
void main() {
  late _MockAuthApi api;
  late AuthRepository repository;

  setUp(() {
    api = _MockAuthApi();
    repository = AuthRepository(api);
  });

  User fakeUser({
    String uid = 'u1',
    String? email = 'emily@example.com',
    String? displayName = 'Emily',
    String? photoUrl,
    bool emailVerified = true,
  }) {
    final user = _MockUser();
    when(() => user.uid).thenReturn(uid);
    when(() => user.email).thenReturn(email);
    when(() => user.displayName).thenReturn(displayName);
    when(() => user.photoURL).thenReturn(photoUrl);
    when(() => user.emailVerified).thenReturn(emailVerified);
    return user;
  }

  group('signIn', () {
    test('maps a Firebase user to an AppUser', () async {
      when(() => api.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => fakeUser());

      final result = await repository.signIn(
        email: 'emily@example.com',
        password: 'secret1',
      );

      expect(result, isA<Success<void>>());
      final user = (result as Success).data;
      expect(user.uid, 'u1');
      expect(user.email, 'emily@example.com');
      expect(user.displayName, 'Emily');
    });

    test('trims the email before sending it', () async {
      when(() => api.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => fakeUser());

      await repository.signIn(
        email: '  emily@example.com  ',
        password: 'secret1',
      );

      verify(() => api.signIn(
            email: 'emily@example.com',
            password: 'secret1',
          )).called(1);
    });

    test('does not trim the password', () async {
      when(() => api.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => fakeUser());

      // Leading or trailing spaces can be part of a password and silently
      // stripping them would lock someone out of their own account.
      await repository.signIn(email: 'e@x.com', password: ' secret ');

      verify(() => api.signIn(email: 'e@x.com', password: ' secret '))
          .called(1);
    });
  });

  group('error mapping', () {
    Future<AppException> failureFrom(Object thrown) async {
      when(() => api.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(thrown);

      final result = await repository.signIn(email: 'e@x.com', password: 'p');
      expect(result, isA<Failure<void>>());
      return (result as Failure).error;
    }

    test('wrong password and unknown user give the SAME message', () async {
      // Security property, not a convenience: answering these differently
      // turns the login screen into a way to discover who has an account.
      final wrongPassword =
          await failureFrom(FirebaseAuthException(code: 'wrong-password'));
      final noSuchUser =
          await failureFrom(FirebaseAuthException(code: 'user-not-found'));
      final badCredential =
          await failureFrom(FirebaseAuthException(code: 'invalid-credential'));

      expect(wrongPassword, isA<BadRequestException>());
      expect(wrongPassword.message, noSuchUser.message);
      expect(wrongPassword.message, badCredential.message);
      expect(wrongPassword.message, 'Email or password is incorrect.');
    });

    test('a network failure is reported as such', () async {
      final error =
          await failureFrom(FirebaseAuthException(code: 'network-request-failed'));
      expect(error, isA<NetworkException>());
    });

    test('a disabled account is unauthorized', () async {
      final error = await failureFrom(FirebaseAuthException(code: 'user-disabled'));
      expect(error, isA<UnauthorizedException>());
    });

    test('rate limiting explains the wait', () async {
      final error =
          await failureFrom(FirebaseAuthException(code: 'too-many-requests'));
      expect(error, isA<BadRequestException>());
      expect(error.message, contains('few minutes'));
    });

    test('an unrecognised auth code still produces a safe message', () async {
      final error =
          await failureFrom(FirebaseAuthException(code: 'something-new'));
      expect(error, isA<UnknownException>());
      expect(error.message, isNotEmpty);
      // The raw code must never be shown to the user.
      expect(error.message, isNot(contains('something-new')));
    });

    test('a Firestore-style error maps through the other branch', () async {
      final error = await failureFrom(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
      expect(error, isA<NetworkException>());
    });

    test('permission-denied becomes unauthorized', () async {
      final error = await failureFrom(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );
      expect(error, isA<UnauthorizedException>());
    });

    test('a plain bug is caught and never escapes as a crash', () async {
      final error = await failureFrom(TypeError());
      expect(error, isA<UnknownException>());
    });

    test('an AppException thrown deliberately passes through unchanged',
        () async {
      const deliberate = ServerException(message: 'Google is misconfigured.');
      final error = await failureFrom(deliberate);
      expect(error, same(deliberate));
    });
  });

  group('signUp', () {
    test('trims the name and email', () async {
      when(() => api.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenAnswer((_) async => fakeUser());

      await repository.signUp(
        name: '  Emily  ',
        email: '  emily@example.com ',
        password: 'secret1',
      );

      verify(() => api.signUp(
            name: 'Emily',
            email: 'emily@example.com',
            password: 'secret1',
          )).called(1);
    });

    test('already-registered gets its own actionable message', () async {
      when(() => api.signUp(
            email: any(named: 'email'),
            password: any(named: 'password'),
            name: any(named: 'name'),
          )).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

      final result = await repository.signUp(
        name: 'Emily',
        email: 'emily@example.com',
        password: 'secret1',
      );

      final error = (result as Failure).error;
      expect(error, isA<BadRequestException>());
      expect(error.message, contains('already registered'));
    });
  });

  group('signOut', () {
    test('reports success', () async {
      when(() => api.signOut()).thenAnswer((_) async {});
      expect(await repository.signOut(), isA<Success<void>>());
      verify(() => api.signOut()).called(1);
    });
  });

  group('password reset', () {
    test('trims the email', () async {
      when(() => api.sendPasswordReset(any())).thenAnswer((_) async {});
      await repository.sendPasswordReset('  emily@example.com  ');
      verify(() => api.sendPasswordReset('emily@example.com')).called(1);
    });
  });
}
