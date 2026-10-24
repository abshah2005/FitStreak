import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/auth_interceptor.dart';
import '../../../core/network/dio_provider.dart';
import 'dto/login_response_dto.dart';
import 'dto/user_dto.dart';

/// Raw HTTP calls for authentication. No logic, no error handling: it either
/// returns a DTO or throws whatever Dio throws. The repository deals with it.
class AuthApi {
  AuthApi(this._dio);

  final Dio _dio;

  static const _login = '/auth/login';
  static const _me = '/auth/me';

  Future<LoginResponseDto> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      _login,
      data: <String, Object>{
        'username': username,
        'password': password,
        'expiresInMins': AppConfig.accessTokenLifetimeMinutes,
      },
      // Login must not carry an old token or trigger the refresh logic.
      options: Options(extra: {AuthInterceptor.skipAuth: true}),
    );
    return LoginResponseDto.fromJson(response.data!);
  }

  Future<UserDto> currentUser() async {
    final response = await _dio.get<Map<String, dynamic>>(_me);
    return UserDto.fromJson(response.data!);
  }
}

final authApiProvider = Provider<AuthApi>((ref) => AuthApi(ref.watch(dioProvider)));
