import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/prefs/local_prefs.dart';
import '../../../core/ui/ui.dart';
import '../application/user_profile_providers.dart';
import '../models/user_profile.dart';
import '../profile_routes.dart';
import 'profile_view_model.dart';
import 'widgets/profile_header.dart';
import 'widgets/reminder_settings_card.dart';

/// Layout intent: the avatar, name and email at the top, then grouped cards
/// — goals, body stats, appearance, reminders — each introduced by a small
/// all-caps label. Sign out is last, in the error colour, outlined rather
/// than filled so it does not read as the screen's main action.
///
/// The theme switch here is what cross-fades the whole app: picking a mode
/// lerps every `ThemeData` value, including all six custom
/// `ThemeExtension`s, over `motion.large`.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);

    return AppScreen(
      title: 'Profile',
      trailing: TextAction(
        label: 'Edit',
        icon: Icons.edit_outlined,
        onTap: () => context.push(ProfileRoutes.edit),
      ),
      body: AsyncStateSwitcher(
        stateKey: switch (profileAsync) {
          AsyncError() => 'error',
          AsyncValue(value: final profile) =>
            profile == null ? 'loading' : 'data',
        },
        child: switch (profileAsync) {
          AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(userProfileProvider),
            ),
          AsyncValue(value: final profile) => profile == null
              // Signed out, or the document vanished. The router is already
              // moving the user; this is just what the frame in between
              // shows.
              ? const _ProfileSkeleton()
              : _ProfileBody(profile: profile),
        },
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final error = ref.watch(
      profileViewModelProvider.select((state) => state.error),
    );

    return ListView(
      padding: space.pageGutter.add(space.scrollBottomInset),
      children: <Widget>[
        ProfileHeader(profile: profile),
        SizedBox(height: space.xl),
        FieldError(message: error?.message),
        const SectionLabel('Daily goals'),
        _GoalsCard(profile: profile),
        SizedBox(height: space.xl),
        const SectionLabel('About you'),
        _BodyStatsCard(profile: profile),
        SizedBox(height: space.xl),
        const SectionLabel('Appearance'),
        const _AppearanceCard(),
        SizedBox(height: space.xl),
        const SectionLabel('Reminders'),
        ReminderSettingsCard(profile: profile),
        SizedBox(height: space.xxl),
        const _SignOutButton(),
      ],
    );
  }
}

class _GoalsCard extends StatelessWidget {
  const _GoalsCard({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return Row(
      children: <Widget>[
        Expanded(
          child: StatTile(
            icon: Icons.directions_walk_rounded,
            label: 'Step goal',
            value: profile.stepGoal,
            unit: 'steps',
            accent: colors.primary,
          ),
        ),
        SizedBox(width: space.md),
        Expanded(
          child: StatTile(
            icon: Icons.water_drop_outlined,
            label: 'Water goal',
            value: profile.waterGoalMl,
            unit: 'ml',
            accent: colors.accentText,
          ),
        ),
      ],
    );
  }
}

class _BodyStatsCard extends StatelessWidget {
  const _BodyStatsCard({required this.profile});

  final UserProfile profile;

  /// Drops a trailing `.0` so 70.0 reads as "70".
  static String _trim(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final bmi = profile.bmi;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          _DetailRow(
            icon: Icons.cake_outlined,
            label: 'Age',
            value: profile.age == null ? 'Not set' : '${profile.age} years',
          ),
          const _RowDivider(),
          _DetailRow(
            icon: Icons.monitor_weight_outlined,
            label: 'Weight',
            value: profile.weightKg == null
                ? 'Not set'
                : '${_trim(profile.weightKg!)} kg',
          ),
          const _RowDivider(),
          _DetailRow(
            icon: Icons.height_rounded,
            label: 'Height',
            value: profile.heightCm == null
                ? 'Not set'
                : '${_trim(profile.heightCm!)} cm',
          ),
          const _RowDivider(),
          _DetailRow(
            icon: Icons.wc_outlined,
            label: 'Gender',
            value: profile.gender?.label ?? 'Not set',
          ),
          if (bmi != null) ...<Widget>[
            const _RowDivider(),
            _DetailRow(
              icon: Icons.favorite_outline_rounded,
              label: 'BMI',
              value: '${bmi.toStringAsFixed(1)} · ${profile.bmiCategory}',
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: space.lg, vertical: space.lg),
      child: Row(
        children: <Widget>[
          Icon(icon, size: shape.iconMedium, color: colors.textSecondary),
          SizedBox(width: space.md),
          Expanded(child: Text(label, style: context.type.body)),
          Text(value, style: context.type.bodyStrong),
        ],
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.symmetric(horizontal: context.space.lg),
        child: Divider(height: context.shape.hairline),
      );
}

class _AppearanceCard extends ConsumerWidget {
  const _AppearanceCard();

  static const Map<ThemeMode, String> _labels = <ThemeMode, String>{
    ThemeMode.system: 'System',
    ThemeMode.light: 'Light',
    ThemeMode.dark: 'Dark',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final mode = ref.watch(themeModeProvider);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Theme', style: context.type.title),
          SizedBox(height: space.md),
          // Labels without icons: three segments carrying both an icon and
          // a label are wider than a narrow phone at a large font scale,
          // and the last one ends up clipped off the edge.
          SegmentedChips<ThemeMode>(
            values: _labels.keys.toList(growable: false),
            selected: mode,
            labelOf: (value) => _labels[value]!,
            onChanged: (value) =>
                ref.read(themeModeProvider.notifier).set(value),
          ),
          SizedBox(height: space.md),
          Text(
            'Remembered on this device. Switching cross-fades the whole app.',
            style: context.type.caption.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSigningOut = ref.watch(
      profileViewModelProvider.select((state) => state.isSigningOut),
    );

    return AppButton(
      label: 'Sign out',
      icon: Icons.logout_rounded,
      variant: AppButtonVariant.outlined,
      isLoading: isSigningOut,
      onPressed: () => _confirmSignOut(context, ref),
    );
  }

  /// Confirmed rather than immediate: an accidental sign-out means finding
  /// your password again, and the button sits right under a scrolling list.
  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAppSheet<bool>(
      context: context,
      builder: (sheetContext) => const _SignOutSheet(),
    );
    if (confirmed ?? false) {
      await ref.read(profileViewModelProvider.notifier).signOut();
    }
  }
}

class _SignOutSheet extends StatelessWidget {
  const _SignOutSheet();

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Sign out?', style: context.type.title),
        SizedBox(height: space.md),
        Text(
          'Your habits and progress stay in the cloud. You can sign back in '
          'any time.',
          style: context.type.body.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        SizedBox(height: space.xl),
        AppButton(
          label: 'Sign out',
          variant: AppButtonVariant.danger,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        SizedBox(height: space.md),
        AppButton(
          label: 'Cancel',
          variant: AppButtonVariant.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return ShimmerScope(
      child: ListView(
        padding: space.pageGutter.add(space.scrollBottomInset),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          Row(
            children: <Widget>[
              SkeletonBox.circle(diameter: space.xxxl + space.lg),
              SizedBox(width: space.lg),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    SkeletonBox.line(width: 140),
                    SizedBox(height: 8),
                    SkeletonBox.line(width: 180),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: space.xl),
          SkeletonBox(height: space.xxxl * 2),
          SizedBox(height: space.xl),
          SkeletonBox(height: space.xxxl * 4),
        ],
      ),
    );
  }
}
