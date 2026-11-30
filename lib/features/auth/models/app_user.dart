import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/foundation.dart';

/// Who is signed in, as the rest of the app sees them.
///
/// This is **identity only** — it comes from Firebase Auth and nothing else
/// writes it. Body stats, goals and reminder settings live in the user's
/// Firestore document and belong to the profile feature ([UserProfile]).
/// Keeping them apart matters because they change for different reasons: a
/// display name changes when the auth provider says so, a step goal changes
/// when the user edits it.
@immutable
final class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.emailVerified,
    this.displayName,
    this.photoUrl,
  });

  /// Firebase's `User.email` is nullable because some providers (phone,
  /// anonymous) have no address. Both of ours — email/password and Google —
  /// always supply one, so an empty string here means something is wrong
  /// rather than being a case the UI must handle.
  factory AppUser.fromFirebase(User user) => AppUser(
        uid: user.uid,
        email: user.email ?? '',
        emailVerified: user.emailVerified,
        displayName: user.displayName,
        photoUrl: user.photoURL,
      );

  final String uid;
  final String email;
  final bool emailVerified;
  final String? displayName;
  final String? photoUrl;

  /// Best available name for greeting the user. Falls back to the part of
  /// the email before the `@` so a Google account without a display name
  /// still gets something human.
  String get friendlyName {
    final name = displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    final local = email.split('@').first;
    return local.isEmpty ? 'there' : local;
  }

  /// One or two letters for the avatar placeholder.
  String get initials {
    final parts = friendlyName
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList(growable: false);
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return _firstLetter(parts.first);
    return _firstLetter(parts.first) + _firstLetter(parts.last);
  }

  /// Takes the first *rune*, not the first code unit, so a name starting
  /// with an emoji or an astral-plane character does not get sliced in half
  /// into an invalid surrogate.
  static String _firstLetter(String word) =>
      String.fromCharCode(word.runes.first).toUpperCase();

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.email == email &&
      other.emailVerified == emailVerified &&
      other.displayName == displayName &&
      other.photoUrl == photoUrl;

  @override
  int get hashCode =>
      Object.hash(uid, email, emailVerified, displayName, photoUrl);

  @override
  String toString() => 'AppUser($uid, $email)';
}
