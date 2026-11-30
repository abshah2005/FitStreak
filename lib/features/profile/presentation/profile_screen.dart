import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/prefs/local_prefs.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/inline_error_banner.dart';
import '../../../core/widgets/loading_view.dart';
import '../application/reminder_settings_controller.dart';
import '../application/user_profile_providers.dart';
import '../models/reminder_settings.dart';
import '../models/user_profile.dart';
import '../profile_routes.dart';
import 'profile_view_model.dart';
import 'widgets/profile_header.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            onPressed: () => context.push(ProfileRoutes.edit),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit profile',
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(userProfileProvider),
        ),
        data: (profile) => profile == null
            // Signed out, or the document vanished. The router is already
            // moving the user; this is just what the frame in between shows.
            ? const LoadingView()
            : _ProfileBody(profile: profile),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final action = ref.watch(profileViewModelProvider);
    final themeMode = ref.watch(themeModeProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ProfileHeader(profile: profile),
        const SizedBox(height: 28),
        InlineErrorBanner(error: action.error),

        const _SectionLabel('Daily goals'),
        Card(
          child: Column(
            children: [
              _StatTile(
                icon: Icons.directions_walk_rounded,
                color: theme.metrics.steps,
                label: 'Step goal',
                value: '${profile.stepGoal} steps',
              ),
              const Divider(),
              _StatTile(
                icon: Icons.water_drop_outlined,
                color: theme.metrics.water,
                label: 'Water goal',
                value: '${profile.waterGoalMl} ml',
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        const _SectionLabel('About you'),
        Card(
          child: Column(
            children: [
              _StatTile(
                icon: Icons.cake_outlined,
                label: 'Age',
                value: profile.age == null ? 'Not set' : '${profile.age} years',
              ),
              const Divider(),
              _StatTile(
                icon: Icons.monitor_weight_outlined,
                label: 'Weight',
                value: profile.weightKg == null
                    ? 'Not set'
                    : '${_trim(profile.weightKg!)} kg',
              ),
              const Divider(),
              _StatTile(
                icon: Icons.height_rounded,
                label: 'Height',
                value: profile.heightCm == null
                    ? 'Not set'
                    : '${_trim(profile.heightCm!)} cm',
              ),
              const Divider(),
              _StatTile(
                icon: Icons.wc_outlined,
                label: 'Gender',
                value: profile.gender?.label ?? 'Not set',
              ),
              if (profile.bmi != null) ...[
                const Divider(),
                _StatTile(
                  icon: Icons.favorite_outline_rounded,
                  label: 'BMI',
                  value: '${profile.bmi!.toStringAsFixed(1)} '
                      '· ${profile.bmiCategory}',
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),
        const _SectionLabel('Appearance'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Theme', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                // Labels without icons: three segments carrying both an icon
                // and a label are wider than a narrow phone at a large font
                // scale, and the last one ends up clipped off the edge.
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      ref.read(themeModeProvider.notifier).set(selection.first),
                ),
                const SizedBox(height: 8),
                Text(
                  'Remembered on this device.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 24),
        const _SectionLabel('Reminders'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _ReminderSettingsForm(profile: profile),
          ),
        ),

        const SizedBox(height: 32),
        OutlinedButton.icon(
          onPressed: action.isSigningOut
              ? null
              : () => _confirmSignOut(context, ref),
          icon: action.isSigningOut
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                )
              : const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: theme.colorScheme.error,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ],
    );
  }

  /// Confirmed rather than immediate: an accidental sign-out means finding
  /// your password again, and the button sits right under a scrolling list.
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your habits and progress stay in the cloud. You can sign back in '
          'any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(profileViewModelProvider.notifier).signOut();
    }
  }

  /// Drops a trailing `.0` so 70.0 reads as "70".
  static String _trim(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: color ?? theme.colorScheme.onSurfaceVariant),
      title: Text(label),
      trailing: Text(
        value,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Water interval reminder controls. Every change writes straight through
/// `ReminderSettingsController`, the same "no local draft, the stream is
/// the only state" approach as the theme switcher above — there is no save
/// button because there is nothing to lose by navigating away mid-edit.
///
/// Per-habit reminder times are not here: they live on each habit, edited
/// from the Habits tab.
class _ReminderSettingsForm extends ConsumerWidget {
  const _ReminderSettingsForm({required this.profile});

  final UserProfile profile;

  static const _intervalOptions = [30, 60, 90, 120, 180, 240];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = profile.reminderSettings;

    void apply(ReminderSettings next) =>
        ref.read(reminderSettingsControllerProvider).update(profile, next);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Water reminders'),
          subtitle: const Text('A notification every interval, during your chosen hours.'),
          value: settings.waterRemindersEnabled,
          onChanged: (enabled) =>
              apply(settings.copyWith(waterRemindersEnabled: enabled)),
        ),
        if (settings.waterRemindersEnabled) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _LabelledDropdown<int>(
                  label: 'Every',
                  value: settings.waterIntervalMinutes,
                  items: _intervalOptions,
                  itemLabel: (minutes) =>
                      minutes < 60 ? '$minutes min' : '${minutes / 60} h',
                  onChanged: (minutes) =>
                      apply(settings.copyWith(waterIntervalMinutes: minutes)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabelledDropdown<int>(
                  label: 'From',
                  value: settings.waterStartHour,
                  items: List.generate(24, (hour) => hour),
                  itemLabel: _formatHour,
                  onChanged: (hour) {
                    final endHour =
                        hour >= settings.waterEndHour ? hour + 1 : settings.waterEndHour;
                    apply(settings.copyWith(
                      waterStartHour: hour,
                      waterEndHour: endHour.clamp(0, 23),
                    ));
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LabelledDropdown<int>(
                  label: 'Until',
                  value: settings.waterEndHour,
                  items: [
                    for (var hour = settings.waterStartHour + 1; hour <= 23; hour++) hour,
                  ],
                  itemLabel: _formatHour,
                  onChanged: (hour) => apply(settings.copyWith(waterEndHour: hour)),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Text(
          'Per-habit reminders are set on each habit, in the Habits tab.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _formatHour(int hour) {
    final period = hour < 12 ? 'AM' : 'PM';
    final display = hour % 12 == 0 ? 12 : hour % 12;
    return '$display:00 $period';
  }
}

class _LabelledDropdown<T> extends StatelessWidget {
  const _LabelledDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: items.contains(value) ? value : items.first,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: [
        for (final item in items)
          DropdownMenuItem(value: item, child: Text(itemLabel(item))),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    );
  }
}
