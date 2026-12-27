import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../design/tokens.dart';
import 'pressable.dart';

/// The app's text field.
///
/// What it adds over `TextFormField`:
///
/// - **Animated focus.** On focus the border goes primary, the fill lifts to
///   `surface`, and the leading icon tints — all over `motion.micro`, all
///   implicit.
/// - **Animated inline error.** The message slides down and fades in under
///   the field via `AnimatedSize` + `AnimatedSwitcher`, instead of Material
///   popping a line of red text into existence and reflowing the form.
/// - A single [Form] validator path, so screens keep using `Validators`.
class AppField extends StatefulWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.enabled = true,
    this.obscureText = false,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.suffixText,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final IconData? icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool enabled;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final String? hint;
  final String? suffixText;

  /// Digit-only / decimal filtering for the numeric fields on the profile
  /// form. Passed through rather than inferred from [keyboardType], because
  /// a numeric keyboard still lets a paste through.
  final List<TextInputFormatter>? inputFormatters;

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (_focused == _focusNode.hasFocus) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    return FormField<String>(
      validator: (_) => widget.validator?.call(widget.controller.text),
      builder: (field) {
        final error = field.errorText;
        final hasError = error != null;
        final borderColour = switch ((hasError, _focused)) {
          (true, _) => colors.error,
          (false, true) => colors.primary,
          (false, false) => colors.border,
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(left: space.xs / 2, bottom: space.sm),
              child: AnimatedDefaultTextStyle(
                duration: motion.micro,
                curve: motion.inPlace,
                style: context.type.label.copyWith(
                  color: hasError
                      ? colors.errorText
                      : _focused
                          ? colors.primaryText
                          : colors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(widget.label),
              ),
            ),
            AnimatedContainer(
              duration: motion.micro,
              curve: motion.inPlace,
              decoration: BoxDecoration(
                color: _focused ? colors.surface : colors.surfaceAlt,
                borderRadius: shape.radiusSmall,
                border: Border.all(
                  color: borderColour,
                  width: _focused || hasError
                      ? shape.hairline * 1.5
                      : shape.hairline,
                ),
              ),
              child: Row(
                children: <Widget>[
                  if (widget.icon != null)
                    Padding(
                      padding: EdgeInsets.only(left: space.lg, right: space.md),
                      // The icon's tint is the clearest focus signal, so it
                      // is tweened rather than cut. `AnimatedContainer`
                      // cannot do it — it animates its own decoration, not
                      // its child's colour.
                      child: TweenAnimationBuilder<Color?>(
                        tween: ColorTween(
                          end: hasError
                              ? colors.error
                              : _focused
                                  ? colors.primary
                                  : colors.textSecondary,
                        ),
                        duration: motion.micro,
                        curve: motion.inPlace,
                        builder: (context, colour, _) => Icon(
                          widget.icon,
                          size: shape.iconMedium,
                          color: colour,
                        ),
                      ),
                    ),
                  Expanded(
                    child: TextField(
                      controller: widget.controller,
                      focusNode: _focusNode,
                      enabled: widget.enabled,
                      obscureText: widget.obscureText,
                      keyboardType: widget.keyboardType,
                      textInputAction: widget.textInputAction,
                      textCapitalization: widget.textCapitalization,
                      autofillHints: widget.autofillHints,
                      inputFormatters: widget.inputFormatters,
                      style: context.type.body,
                      cursorColor: colors.primary,
                      onChanged: (value) {
                        // Re-validate as they type only once the field has
                        // already failed: validating from the first
                        // keystroke means "e" is an invalid email.
                        if (field.hasError) field.validate();
                        widget.onChanged?.call(value);
                      },
                      onSubmitted: (_) => widget.onSubmitted?.call(),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: widget.hint,
                        hintStyle: context.type.body.copyWith(
                          color: colors.textSecondary,
                        ),
                        suffixText: widget.suffixText,
                        suffixStyle: context.type.label.copyWith(
                          color: colors.textSecondary,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        filled: false,
                        // The end padding keeps a unit suffix ("steps",
                        // "ml") off the field's right edge.
                        contentPadding: EdgeInsetsDirectional.only(
                          start: widget.icon == null ? space.lg : 0,
                          end: widget.suffix == null ? space.lg : 0,
                          top: space.lg,
                          bottom: space.lg,
                        ),
                      ),
                    ),
                  ),
                  if (widget.suffix != null)
                    Padding(
                      padding: EdgeInsets.only(right: space.sm),
                      child: widget.suffix,
                    ),
                ],
              ),
            ),
            FieldError(message: error),
          ],
        );
      },
    );
  }
}

/// The animated error line under a field, or under a whole form.
///
/// `AnimatedSize` around an `AnimatedSwitcher`: the switcher cross-fades the
/// text and the size animates the gap opening, so appearing, changing
/// message and disappearing all animate. Renders nothing at all when
/// [message] is null, so callers place it unconditionally.
class FieldError extends StatelessWidget {
  const FieldError({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;
    final text = message;

    return AnimatedSize(
      duration: motion.standard,
      curve: motion.inPlace,
      alignment: Alignment.topLeft,
      child: AnimatedSwitcher(
        duration: motion.standard,
        switchInCurve: motion.enter,
        switchOutCurve: motion.exit,
        child: text == null
            ? const SizedBox(width: double.infinity)
            : Padding(
                key: ValueKey<String>(text),
                padding: EdgeInsets.only(
                  left: space.xs,
                  top: space.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: shape.iconSmall,
                      color: colors.errorText,
                    ),
                    SizedBox(width: space.sm),
                    Expanded(
                      child: Text(
                        text,
                        style: context.type.caption.copyWith(
                          color: colors.errorText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// A password field: an [AppField] plus the show/hide toggle, with the eye
/// icon swapping through an `AnimatedSwitcher` rather than jumping.
class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
    this.enabled = true,
    this.autofillHints = const <String>[AutofillHints.password],
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final bool enabled;
  final Iterable<String> autofillHints;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final shape = context.shape;

    return AppField(
      controller: widget.controller,
      label: widget.label,
      icon: Icons.lock_outline_rounded,
      validator: widget.validator,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      enabled: widget.enabled,
      obscureText: _obscured,
      autofillHints: widget.autofillHints,
      suffix: Pressable(
        onTap: () => setState(() => _obscured = !_obscured),
        borderRadius: shape.radiusPill,
        semanticLabel: _obscured ? 'Show password' : 'Hide password',
        child: Center(
          child: AnimatedSwitcher(
            duration: motion.micro,
            switchInCurve: motion.enter,
            switchOutCurve: motion.exit,
            child: Icon(
              _obscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              key: ValueKey<bool>(_obscured),
              size: shape.iconMedium,
              color: context.colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
