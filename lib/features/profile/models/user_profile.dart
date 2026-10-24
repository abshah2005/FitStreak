import 'package:flutter/foundation.dart';

/// The profile screen's view of a user. Different from auth's `User` on
/// purpose: each feature models only what it needs, so the auth feature can
/// change its User without breaking the profile screen.
@immutable
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.username,
    required this.email,
    required this.avatarUrl,
    this.phone,
    this.gender,
    this.birthDate,
    this.location,
    this.jobTitle,
    this.companyName,
    this.department,
  });

  final String fullName;
  final String username;
  final String email;
  final String avatarUrl;
  final String? phone;
  final String? gender;
  final DateTime? birthDate;

  /// Already formatted, e.g. "Phoenix, Arizona, United States".
  final String? location;
  final String? jobTitle;
  final String? companyName;
  final String? department;

  String get initials {
    final parts = fullName.split(' ').where((p) => p.isNotEmpty).take(2);
    final letters = parts.map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }
}
