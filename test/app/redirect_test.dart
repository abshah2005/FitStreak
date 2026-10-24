import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storefront/app/router/app_router.dart';
import 'package:storefront/core/error/app_exception.dart';
import 'package:storefront/features/auth/auth.dart';
import 'package:storefront/features/products/products.dart';

/// The redirect rule is a pure function, so it gets plain unit tests.
/// These encode the app's access rules in one readable place.
void main() {
  const user = User(
    id: 1,
    username: 'emilys',
    email: 'e@x.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    avatarUrl: '',
  );

  const signedIn = AsyncData<SessionState>(Authenticated(user));
  const signedOut = AsyncData<SessionState>(Unauthenticated());
  const checking = AsyncLoading<SessionState>();
  const failed = AsyncError<SessionState>(NetworkException(), StackTrace.empty);

  group('while checking the stored session', () {
    test('everything goes to splash', () {
      expect(redirectFor(checking, ProductsRoutes.list), AuthRoutes.splash);
      expect(redirectFor(checking, AuthRoutes.splash), isNull);
    });

    test('a failed check stays on splash (it shows retry)', () {
      expect(redirectFor(failed, AuthRoutes.splash), isNull);
      expect(redirectFor(failed, ProductsRoutes.list), AuthRoutes.splash);
    });
  });

  group('signed out', () {
    test('protected pages redirect to login', () {
      expect(redirectFor(signedOut, ProductsRoutes.list), AuthRoutes.login);
      expect(redirectFor(signedOut, ProductsRoutes.detail(5)), AuthRoutes.login);
      expect(redirectFor(signedOut, AuthRoutes.splash), AuthRoutes.login);
    });

    test('login itself is allowed', () {
      expect(redirectFor(signedOut, AuthRoutes.login), isNull);
    });
  });

  group('signed in', () {
    test('splash and login move on to products', () {
      expect(redirectFor(signedIn, AuthRoutes.splash), ProductsRoutes.list);
      expect(redirectFor(signedIn, AuthRoutes.login), ProductsRoutes.list);
    });

    test('app pages are allowed', () {
      expect(redirectFor(signedIn, ProductsRoutes.detail(5)), isNull);
    });
  });
}
