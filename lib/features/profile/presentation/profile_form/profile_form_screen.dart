import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/validation/validators.dart';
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
/// for their weight before they have seen the app work is a good way to
/// lose them, so onboarding offers "Skip for now" and accepts the defaults.
///
/// Layout intent: one column of [AppField]s with animated focus states,
/// grouped under small all-caps labels, the gender choice as chips rather
/// than a dropdown, and the primary action pinned at the bottom of the
/// scroll.
class ProfileFormScreen extends ConsumerStatefulWidget {
  const ProfileFormScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  ConsumerState<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends ConsumerState<ProfileFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _age = TextEditingController();
  final TextEditingController _weight = TextEditingController();
  final TextEditingController _height = TextEditingController();
  final TextEditingController _stepGoal = TextEditingController();
  final TextEditingController _waterGoal = TextEditingController();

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

    // An existing water goal is the user's own choice, so never overwrite
    // it.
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
    final space = context.space;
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

    return AppScreen(
      title: widget.isEditing ? 'Edit profile' : 'A few details',
      subtitle: widget.isEditing
          ? null
          : 'This helps us estimate your distance, calories and a water goal '
              'that suits you.',
      leading: widget.isEditing ? BackChevron(onTap: () => context.pop()) : null,
      trailing: widget.isEditing
          ? null
          : TextAction(
              label: 'Skip for now',
              onTap: busy ? null : () => _submit(skipStats: true),
            ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: space.pageGutter.add(space.scrollBottomInset),
          children: <Widget>[
            FieldError(message: state.error?.message),
            SizedBox(height: space.sm),
            AppField(
              controller: _name,
              label: 'Name',
              icon: Icons.person_outline_rounded,
              enabled: !busy,
              validator: Validators.name,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => viewModel.clearError(),
            ),
            SizedBox(height: space.xl),
            const SectionLabel('About you · optional'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: _NumberField(
                    controller: _age,
                    label: 'Age',
                    suffix: 'yrs',
                    enabled: !busy,
                    validator: Validators.optional(Validators.age),
                  ),
                ),
                SizedBox(width: space.md),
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
            SizedBox(height: space.lg),
            _NumberField(
              controller: _height,
              label: 'Height',
              suffix: 'cm',
              allowDecimal: true,
              enabled: !busy,
              validator: Validators.optional(Validators.heightCm),
            ),
            SizedBox(height: space.lg),
            _GenderChips(
              selected: _gender,
              enabled: !busy,
              onChanged: (gender) => setState(() => _gender = gender),
            ),
            SizedBox(height: space.xl),
            const SectionLabel('Daily goals'),
            _NumberField(
              controller: _stepGoal,
              label: 'Step goal',
              suffix: 'steps',
              enabled: !busy,
              icon: Icons.directions_walk_rounded,
              validator: (value) =>
                  Validators.goal(value, min: 500, max: 100000),
            ),
            SizedBox(height: space.lg),
            _NumberField(
              controller: _waterGoal,
              label: 'Water goal',
              suffix: 'ml',
              enabled: !busy,
              icon: Icons.water_drop_outlined,
              onChanged: () => _waterGoalEdited = true,
              validator: (value) => Validators.goal(value, min: 500, max: 8000),
            ),
            SizedBox(height: space.xxl),
            AppButton(
              label: widget.isEditing ? 'Save changes' : 'Start tracking',
              isLoading: busy,
              onPressed: busy ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _GenderChips extends StatelessWidget {
  const _GenderChips({
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final Gender? selected;
  final bool enabled;
  final ValueChanged<Gender?> onChanged;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(left: space.xs, bottom: space.sm),
          child: Text(
            'Gender',
            style: context.type.label.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        Wrap(
          spacing: space.sm,
          runSpacing: space.sm,
          children: <Widget>[
            for (final gender in Gender.values)
              AppChip(
                label: gender.label,
                selected: selected == gender,
                showSelectedCheck: true,
                // Tapping the selected chip clears it: gender is optional
                // and there has to be a way back to "not set".
                onTap: !enabled
                    ? null
                    : () => onChanged(selected == gender ? null : gender),
              ),
          ],
        ),
      ],
    );
  }
}

/// An [AppField] with the numeric keyboard, a unit suffix and the
/// paste-proof input filter.
class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.enabled,
    this.validator,
    this.allowDecimal = false,
    this.icon,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final bool enabled;
  final String? Function(String?)? validator;
  final bool allowDecimal;
  final IconData? icon;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return AppField(
      controller: controller,
      label: label,
      icon: icon,
      enabled: enabled,
      validator: validator,
      suffixText: suffix,
      keyboardType: allowDecimal
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        if (allowDecimal)
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
        else
          FilteringTextInputFormatter.digitsOnly,
      ],
      onChanged: onChanged == null ? null : (_) => onChanged!(),
    );
  }
}
