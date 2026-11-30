/// Used only to pick a default stride estimate and to display back to the
/// user. Nothing in the app branches on it beyond that, and
/// [preferNotToSay] is a first-class option rather than an afterthought.
enum Gender {
  male('Male'),
  female('Female'),
  preferNotToSay('Prefer not to say');

  const Gender(this.label);

  final String label;

  /// The string stored in Firestore. Uses the enum name rather than its
  /// index, so reordering this enum later cannot silently change what every
  /// existing document means.
  String get storageValue => name;

  /// Returns null for a missing or unrecognised value, so an old or
  /// hand-edited document degrades to "not set" instead of crashing.
  static Gender? fromStorage(Object? value) {
    if (value is! String) return null;
    for (final gender in values) {
      if (gender.name == value) return gender;
    }
    return null;
  }
}
