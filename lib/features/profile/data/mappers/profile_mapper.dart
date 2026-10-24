import '../../models/user_profile.dart';
import '../dto/profile_dto.dart';

extension ProfileDtoMapper on ProfileDto {
  UserProfile toModel() {
    final name = '$firstName $lastName'.trim();
    final place = [address?.city, address?.state, address?.country]
        .whereType<String>()
        .where((part) => part.isNotEmpty)
        .join(', ');

    return UserProfile(
      fullName: name.isEmpty ? username : name,
      username: username,
      email: email,
      avatarUrl: image,
      phone: phone,
      gender: gender,
      birthDate: _parseDate(birthDate),
      location: place.isEmpty ? null : place,
      jobTitle: company?.title,
      companyName: company?.name,
      department: company?.department,
    );
  }

  /// DummyJSON sends dates like "1996-5-30" (no zero padding), which
  /// DateTime.tryParse rejects, so we split it by hand.
  static DateTime? _parseDate(String? raw) {
    if (raw == null) return null;
    final direct = DateTime.tryParse(raw);
    if (direct != null) return direct;
    final parts = raw.split('-').map(int.tryParse).toList();
    if (parts.length != 3 || parts.contains(null)) return null;
    return DateTime(parts[0]!, parts[1]!, parts[2]!);
  }
}
