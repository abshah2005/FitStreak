import 'user_dto.dart';

/// `POST /auth/login` returns the user fields and both tokens in one object.
class LoginResponseDto {
  const LoginResponseDto({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) => LoginResponseDto(
        user: UserDto.fromJson(json),
        // Older DummyJSON versions called it `token`.
        accessToken: (json['accessToken'] ?? json['token']) as String,
        refreshToken: json['refreshToken'] as String,
      );

  final UserDto user;
  final String accessToken;
  final String refreshToken;
}
