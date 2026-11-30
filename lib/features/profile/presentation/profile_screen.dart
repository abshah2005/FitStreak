import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/prefs/local_prefs.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/inline_error_banner.dart';
import '../../../core/widgets/loading_view.dart';
import '../application/user_profile_providers.dart';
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
        const _SectionLabel('Coming next'),
        const Card(
          child: Column(
            children: [
              _Upcoming(
                icon: Icons.notifications_none_rounded,
                title: 'Reminder times',
                subtitle: 'Water interval and habit reminders — Phase 5',
              ),
            ],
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

class _Upcoming extends StatelessWidget {
  const _Upcoming({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: scheme.onSurfaceVariant),
      title: Text(title),
      subtitle: Text(subtitle),
      enabled: false,
    );
  }
}
