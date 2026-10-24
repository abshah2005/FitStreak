import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../../core/network/request_guard.dart';
import '../../../core/storage/token_storage.dart';
import '../models/user.dart';
import 'auth_api.dart';
import 'mappers/user_mapper.dart';

/// Single source of truth for "who is signed in".
///
/// It coordinates two data sources (the API and secure token storage) and
/// hides both from the rest of the app. Callers get a [Result], never an
/// exception, and never see a DTO or a token.
class AuthRepository {
  AuthRepository({required AuthApi api, required TokenStorage tokenStorage})
      : _api = api,
        _tokenStorage = tokenStorage;

  final AuthApi _api;
  final TokenStorage _tokenStorage;

  Future<Result<User>> login({required String username, required String password}) =>
      guardRequest(() async {
        final dto = await _api.login(username: username, password: password);
        await _tokenStorage.saveTokens(
          accessToken: dto.accessToken,
          refreshToken: dto.refreshToken,
        );
        return dto.user.toModel();
      });

  /// Validates the stored session against the server (`GET /auth/me`).
  Future<Result<User>> currentUser() =>
      guardRequest(() async => (await _api.currentUser()).toModel());

  Future<bool> hasStoredSession() async => await _tokenStorage.readRefreshToken() != null;

  /// DummyJSON has no logout endpoint. With a real backend you would also
  /// call it here to revoke the refresh token server-side.
  Future<void> logout() => _tokenStorage.clear();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
    api: ref.watch(authApiProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  ),
);
