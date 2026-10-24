import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:storefront/core/error/app_exception.dart';
import 'package:storefront/core/error/result.dart';
import 'package:storefront/features/auth/application/session_controller.dart';
import 'package:storefront/features/auth/application/session_state.dart';
import 'package:storefront/features/auth/data/auth_repository.dart';
import 'package:storefront/features/auth/models/user.dart';
import 'package:storefront/features/auth/presentation/login/login_state.dart';
import 'package:storefront/features/auth/presentation/login/login_view_model.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

/// ViewModel tests: swap the repository with a mock through a Riverpod
/// override, then drive the ViewModel like the screen would. No widgets.
void main() {
  late MockAuthRepository repository;
  late ProviderContainer container;

  const user = User(
    id: 1,
    username: 'emilys',
    email: 'emily@example.com',
    firstName: 'Emily',
    lastName: 'Johnson',
    avatarUrl: '',
  );

  setUp(() async {
    repository = MockAuthRepository();
    when(() => repository.hasStoredSession()).thenAnswer((_) async => false);

    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
      retry: (retryCount, error) => null,
    );
    addTearDown(container.dispose);

    // Keep the auto-dispose ViewModel alive for the whole test.
    container.listen<LoginState>(loginViewModelProvider, (previous, next) {});

    // Let the session finish its startup check, like the splash screen does.
    await container.read(sessionControllerProvider.future);
  });

  LoginViewModel viewModel() => container.read(loginViewModelProvider.notifier);

  test('empty username is rejected without calling the API', () async {
    await viewModel().submit(username: '  ', password: 'secret');

    expect(container.read(loginViewModelProvider).errorMessage, 'Please enter your username.');
    verifyNever(() => repository.login(username: any(named: 'username'), password: any(named: 'password')));
  });

  test('successful login signs the session in', () async {
    when(() => repository.login(username: 'emilys', password: 'emilyspass'))
        .thenAnswer((_) async => const Success(user));

    await viewModel().submit(username: 'emilys', password: 'emilyspass');

    final session = container.read(sessionControllerProvider).value;
    expect(session, isA<Authenticated>());
    expect((session! as Authenticated).user.username, 'emilys');
  });

  test('failed login shows the server message and stops loading', () async {
    when(() => repository.login(username: any(named: 'username'), password: any(named: 'password')))
        .thenAnswer((_) async => const Failure(BadRequestException('Invalid credentials')));

    await viewModel().submit(username: 'emilys', password: 'wrong');

    final state = container.read(loginViewModelProvider);
    expect(state.isSubmitting, isFalse);
    expect(state.errorMessage, 'Invalid credentials');
    expect(container.read(sessionControllerProvider).value, isA<Unauthenticated>());
  });
}
