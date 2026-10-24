import '../../models/user.dart';
import '../dto/user_dto.dart';

/// DTO -> model. Kept separate so both sides can change independently.
extension UserDtoMapper on UserDto {
  User toModel() => User(
        id: id,
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        avatarUrl: image,
      );
}
