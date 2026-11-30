/// Form validators, shared by login, registration and onboarding.
///
/// Each returns `null` when the value is acceptable and an error message
/// otherwise, which is the contract Flutter's `TextFormField.validator`
/// expects. They are pure functions, so they are tested directly rather than
/// through a widget.
///
/// The numeric bounds are deliberately generous. Their job is to catch a
/// mistyped `700` kg, not to tell anyone what a plausible body is.
abstract final class Validators {
  // Permissive on purpose: `something@something.something` with no spaces.
  // Anything stricter starts rejecting addresses that really exist, and the
  // real proof of an email is whether Firebase accepts it.
  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Firebase's own minimum. Rejecting more than this here would only mean
  /// the user finds out about our extra rule after a round trip.
  static const int minPasswordLength = 6;

  static const int minAge = 5;
  static const int maxAge = 120;
  static const double minWeightKg = 20;
  static const double maxWeightKg = 300;
  static const double minHeightCm = 80;
  static const double maxHeightCm = 250;
  static const int minWaterAmountMl = 1;
  static const int maxWaterAmountMl = 5000;

  /// Makes any validator accept an empty field.
  ///
  /// Onboarding asks for age, weight and height but does not require them —
  /// a Google sign-in gives us none of that, and the app still works without
  /// it. So the field must accept blank while still rejecting `9999`.
  ///
  /// ```dart
  /// validator: Validators.optional(Validators.weightKg)
  /// ```
  static String? Function(String?) optional(
    String? Function(String?) validator,
  ) =>
      (value) => (value?.trim().isEmpty ?? true) ? null : validator(value);

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your email address.';
    if (!_email.hasMatch(text)) return 'That does not look like an email address.';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Enter a password.';
    if (text.length < minPasswordLength) {
      return 'Use at least $minPasswordLength characters.';
    }
    return null;
  }

  /// For the login screen, where the password only has to be non-empty.
  /// Applying the length rule here would reject an older account whose
  /// password predates the rule.
  static String? loginPassword(String? value) =>
      (value ?? '').isEmpty ? 'Enter your password.' : null;

  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'Confirm your password.';
    if (value != original) return 'The passwords do not match.';
    return null;
  }

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your name.';
    if (text.length < 2) return 'That name looks too short.';
    return null;
  }

  static String? age(String? value) => _wholeNumberInRange(
        value,
        min: minAge,
        max: maxAge,
        label: 'age',
        unit: 'years',
      );

  static String? weightKg(String? value) => _decimalInRange(
        value,
        min: minWeightKg,
        max: maxWeightKg,
        label: 'weight',
        unit: 'kg',
      );

  static String? heightCm(String? value) => _decimalInRange(
        value,
        min: minHeightCm,
        max: maxHeightCm,
        label: 'height',
        unit: 'cm',
      );

  /// Daily goals: steps, millilitres, pages — anything counted.
  static String? goal(String? value, {required int min, required int max}) =>
      _wholeNumberInRange(value, min: min, max: max, label: 'goal', unit: '');

  /// A single custom-amount water entry, not a daily goal — the bounds are
  /// one cup's worth, not a whole day's.
  static String? waterAmountMl(String? value) => _wholeNumberInRange(
        value,
        min: minWaterAmountMl,
        max: maxWaterAmountMl,
        label: 'amount',
        unit: 'ml',
      );

  static String? _wholeNumberInRange(
    String? value, {
    required int min,
    required int max,
    required String label,
    required String unit,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter your $label.';
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Enter a whole number.';
    if (parsed < min || parsed > max) {
      return unit.isEmpty
          ? 'Enter a $label between $min and $max.'
          : 'Enter a $label between $min and $max $unit.';
    }
    return null;
  }

  static String? _decimalInRange(
    String? value, {
    required double min,
    required double max,
    required String label,
    required String unit,
  }) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return 'Enter your $label.';
    final parsed = double.tryParse(text);
    if (parsed == null) return 'Enter a number.';
    if (parsed < min || parsed > max) {
      return 'Enter a $label between ${min.toInt()} and ${max.toInt()} $unit.';
    }
    return null;
  }
}
