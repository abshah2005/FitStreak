/// Mirrors the user JSON exactly as the API sends it.
///
/// DTO = Data Transfer Object. It belongs to the data layer only. If the
/// backend renames `image` to `avatar`, you fix it here and in the mapper,
/// and no screen changes.
class UserDto {
  const UserDto({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.image,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) => UserDto(
        id: (json['id'] as num).toInt(),
        username: json['username'] as String,
        email: json['email'] as String? ?? '',
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        image: json['image'] as String? ?? '',
      );

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String image;
}
