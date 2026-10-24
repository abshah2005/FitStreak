import 'package:flutter/foundation.dart';

/// The app's own idea of a user. This is what ViewModels and widgets use.
///
/// Notice: no JSON here, no tokens, and only the fields the app needs.
@immutable
class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatarUrl,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String avatarUrl;

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? username : name;
  }

  @override
  bool operator ==(Object other) =>
      other is User && other.id == id && other.username == username && other.email == email;

  @override
  int get hashCode => Object.hash(id, username, email);
}
