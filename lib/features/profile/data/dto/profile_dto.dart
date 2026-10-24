/// `GET /auth/me` returns a LOT (bank card, SSN, IP, crypto wallet... it's
/// fake data, but real APIs leak like this too).
///
/// Rule: map only what the UI needs. Fields you never parse can't end up in
/// memory dumps, logs or crash reports by accident.
class ProfileDto {
  const ProfileDto({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    this.phone,
    this.gender,
    this.birthDate,
    this.address,
    this.company,
  });

  factory ProfileDto.fromJson(Map<String, dynamic> json) => ProfileDto(
        username: json['username'] as String? ?? '',
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        email: json['email'] as String? ?? '',
        image: json['image'] as String? ?? '',
        phone: json['phone'] as String?,
        gender: json['gender'] as String?,
        birthDate: json['birthDate'] as String?,
        address: _mapOrNull(json['address'], AddressDto.fromJson),
        company: _mapOrNull(json['company'], CompanyDto.fromJson),
      );

  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String image;
  final String? phone;
  final String? gender;
  final String? birthDate;
  final AddressDto? address;
  final CompanyDto? company;

  static T? _mapOrNull<T>(Object? value, T Function(Map<String, dynamic>) parse) =>
      value is Map<String, dynamic> ? parse(value) : null;
}

class AddressDto {
  const AddressDto({this.address, this.city, this.state, this.country});

  factory AddressDto.fromJson(Map<String, dynamic> json) => AddressDto(
        address: json['address'] as String?,
        city: json['city'] as String?,
        state: json['state'] as String?,
        country: json['country'] as String?,
      );

  final String? address;
  final String? city;
  final String? state;
  final String? country;
}

class CompanyDto {
  const CompanyDto({this.name, this.title, this.department});

  factory CompanyDto.fromJson(Map<String, dynamic> json) => CompanyDto(
        name: json['name'] as String?,
        title: json['title'] as String?,
        department: json['department'] as String?,
      );

  final String? name;
  final String? title;
  final String? department;
}
