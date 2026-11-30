import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/validation/validators.dart';
import '../../../../core/widgets/inline_error_banner.dart';
import '../../../auth/auth.dart';
import '../../application/user_profile_providers.dart';
import '../../models/gender.dart';
import '../../models/user_profile.dart';
import 'profile_form_view_model.dart';

/// Collects body stats and daily goals, then writes the profile document.
///
/// Serves two routes with one form:
///   - `/onboarding` (`isEditing: false`) — first run, after signing up
///   - `/profile/edit` (`isEditing: true`) — changing it later
///
/// Everything except the name and the two goals is optional. Asking someone
/// for their weight before they have seen the app work is a good way to lose
/// them, so onboarding offers "Skip for now" and accepts the defaults.
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _height = TextEditingController();
  final _stepGoal = TextEditingController();
  final _waterGoal = TextEditingController();

  Gender? _gender;

  /// Once the user edits the water goal by hand we stop deriving it from
  /// their weight, otherwise typing a weight would silently undo their
  /// choice.
  bool _waterGoalEdited = false;

  @override
  void initState() {
    super.initState();
    _prefill();
    _weight.addListener(_suggestWaterGoal);
  }

  /// Fills the form from the existing document when there is one, falling
  /// back to the auth identity and the configured defaults.
  void _prefill() {
    final profile = ref.read(userProfileProvider).value;
    final user = ref.read(currentUserProvider);

    _name.text = profile?.name ?? user?.friendlyName ?? '';
    _age.text = profile?.age?.toString() ?? '';
    _weight.text = _formatNumber(profile?.weightKg);
    _height.text = _formatNumber(profile?.heightCm);
    _gender = profile?.gender;
    _stepGoal.text = '${profile?.stepGoal ?? AppConfig.defaultStepGoal}';
    _waterGoal.text =
        '${profile?.waterGoalMl ?? AppConfig.fallbackWaterGoalMl}';

    // An existing water goal is the user's own choice, so never overwrite it.
    _waterGoalEdited = profile?.waterGoalMl != null;
  }

  /// Drops a trailing `.0` so a stored 70.0 shows as "70" in the field.
  static String _formatNumber(double? value) {
    if (value == null) return '';
    return value == value.roundToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  @override
  void dispose() {
    _weight.removeListener(_suggestWaterGoal);
    _name.dispose();
    _age.dispose();
    _weight.dispose();
    _height.dispose();
    _stepGoal.dispose();
    _waterGoal.dispose();
    super.dispose();
  }

  void _suggestWaterGoal() {
    if (_waterGoalEdited) return;
    final suggested =
        UserProfile.suggestedWaterGoalMl(_parseDouble(_weight.text));
    final text = '$suggested';
    if (_waterGoal.text != text) _waterGoal.text = text;
  }

  static int? _parseInt(String text) => int.tryParse(text.trim());

  static double? _parseDouble(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  void _submit({bool skipStats = false}) {
    FocusScope.of(context).unfocus();
    if (!skipStats && !(_formKey.currentState?.validate() ?? false)) return;

    ref.read(profileFormViewModelProvider.notifier).submit(
          name: _name.text.trim().isEmpty
              ? (ref.read(currentUserProvider)?.friendlyName ?? 'Me')
              : _name.text,
          age: skipStats ? null : _parseInt(_age.text),
          weightKg: skipStats ? null : _parseDouble(_weight.text),
          heightCm: skipStats ? null : _parseDouble(_height.text),
          gender: skipStats ? null : _gender,
          stepGoal: _parseInt(_stepGoal.text) ?? AppConfig.defaultStepGoal,
          waterGoalMl:
              _parseInt(_waterGoal.text) ?? AppConfig.fallbackWaterGoalMl,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(profileFormViewModelProvider);
    final viewModel = ref.read(profileFormViewModelProvider.notifier);
    final busy = state.isSubmitting;

    // Editing is a pushed screen, so a successful save has to pop it. The
    // onboarding case needs nothing here: the router's redirect moves the
    // user on as soon as the document says onboarding is complete.
    if (widget.isEditing) {
      ref.listen(profileFormViewModelProvider, (previous, next) {
        if (next.savedAt != null && next.savedAt != previous?.savedAt) {
          context.pop();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit profile' : 'A few details'),
        actions: [
          if (!widget.isEditing)
            TextButton(
              onPressed: busy ? null : () => _submit(skipStats: true),
              child: const Text('Skip for now'),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (!widget.isEditing) ...[
                Text(
                  'This helps us estimate your distance, calories and a water '
                  'goal that suits you. You can change any of it later.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),
              ],
              InlineErrorBanner(error: state.error),
              TextFormField(
                controller: _name,
                enabled: !busy,
                validator: Validators.name,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => viewModel.clearError(),
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionLabel('About you', trailing: 'optional'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _NumberField(
                      controller: _age,
                      label: 'Age',
                      suffix: 'yrs',
                      enabled: !busy,
                      validator: Validators.optional(Validators.age),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _NumberField(
                      controller: _weight,
                      label: 'Weight',
                      suffix: 'kg',
                      allowDecimal: true,
                      enabled: !busy,
                      validator: Validators.optional(Validators.weightKg),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _NumberField(
                controller: _height,
                label: 'Height',
                suffix: 'cm',
                allowDecimal: true,
                enabled: !busy,
                validator: Validators.optional(Validators.heightCm),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  for (final gender in Gender.values)
                    ChoiceChip(
                      label: Text(gender.label),
                      selected: _gender == gender,
                      onSelected: busy
                          ? null
                          : (selected) => setState(
                                () => _gender = selected ? gender : null,
                              ),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              const _SectionLabel('Daily goals'),
              const SizedBox(height: 12),
              _NumberField(
                controller: _stepGoal,
                label: 'Step goal',
                suffix: 'steps',
                enabled: !busy,
                icon: Icons.directions_walk_rounded,
                iconColor: theme.metrics.steps,
                validator: (value) =>
                    Validators.goal(value, min: 500, max: 100000),
              ),
              const SizedBox(height: 12),
              _NumberField(
                controller: _waterGoal,
                label: 'Water goal',
                suffix: 'ml',
                enabled: !busy,
                icon: Icons.water_drop_outlined,
                iconColor: theme.metrics.water,
                onChanged: () => _waterGoalEdited = true,
                validator: (value) =>
                    Validators.goal(value, min: 500, max: 8000),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: busy ? null : _submit,
                child: busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        widget.isEditing ? 'Save changes' : 'Start tracking',
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(text, style: theme.textTheme.titleMedium),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          Text(
            trailing!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.enabled,
    this.validator,
    this.allowDecimal = false,
    this.icon,
    this.iconColor,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final bool enabled;
  final String? Function(String?)? validator;
  final bool allowDecimal;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      validator: validator,
      keyboardType: allowDecimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: [
        if (allowDecimal)
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
        else
          FilteringTextInputFormatter.digitsOnly,
      ],
      onChanged: onChanged == null ? null : (_) => onChanged!(),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: icon == null ? null : Icon(icon, color: iconColor),
      ),
    );
  }
}
