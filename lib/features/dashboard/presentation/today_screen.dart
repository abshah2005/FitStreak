import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../habits/habits.dart';
import '../../profile/application/user_profile_providers.dart';
import '../../stats/presentation/widgets/streak_badge.dart';
import '../../steps/application/step_view_providers.dart';
import '../../steps/presentation/step_hero_card.dart';
import '../../steps/presentation/steps_permission_view.dart';
import '../../water/presentation/water_section.dart';

/// Layout intent: one vertical scroll with three beats. A greeting and the
/// streak pill at the top; the raised step panel — gradient ring, 48px
/// tabular counter, three small stats — as the thing the eye lands on; then
/// water and today's habit checklist as ordinary cards below it.
///
/// Exactly three things animate on entry: the ring sweeps `0 -> today` over
/// `large`, the habit rows stagger in, and the streak pill tweens its
/// number. Everything else is already in place when the screen appears.
///
/// This widget watches **nothing**. Every number on it is read by the
/// smallest widget that needs it, so a pedometer reading repaints the ring
/// and does not touch the water card or the habit list.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Scaffold(
      backgroundColor: context.colors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: space.pageGutter
              .add(EdgeInsets.only(top: space.lg))
              .add(space.scrollBottomInset),
          children: <Widget>[
            const _TodayGreeting(),
            SizedBox(height: space.xl),
            const _StepSection(),
            SizedBox(height: space.xl),
            const SectionLabel('Water'),
            const WaterSection(),
            SizedBox(height: space.xl),
            const _HabitsHeader(),
            const TodayHabitsSection(),
          ],
        ),
      ),
    );
  }
}

/// "Good morning, Emily" plus the streak pill.
class _TodayGreeting extends ConsumerWidget {
  const _TodayGreeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only the first name, and only when the profile already has one — this
    // must not rebuild when any other profile field changes.
    final name = ref.watch(
      userProfileProvider.select(
        (profile) => profile.value?.name.split(' ').first ?? '',
      ),
    );

    return ScreenHeader(
      title: name.isEmpty ? _greeting() : '${_greeting()}, $name',
      subtitle: 'Here is how today is going',
      trailing: const StreakBadge(),
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }
}

/// Picks which step view to show, watching only the *phase* — so the
/// permission and manual-entry views never rebuild from a step count, and
/// the switch between them cross-fades.
class _StepSection extends ConsumerWidget {
  const _StepSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phase = ref.watch(stepPhaseProvider);

    return AsyncStateSwitcher(
      stateKey: phase.name,
      child: switch (phase) {
        StepPhase.loading => const StepsLoadingView(),
        StepPhase.permissionRequired =>
          const StepsPermissionView(isPermanent: false),
        StepPhase.permissionBlocked =>
          const StepsPermissionView(isPermanent: true),
        StepPhase.unavailable => const StepsManualEntryView(),
        StepPhase.ready => const StepHeroCard(),
      },
    );
  }
}

class _HabitsHeader extends StatelessWidget {
  const _HabitsHeader();

  @override
  Widget build(BuildContext context) => SectionLabel(
        "Today's habits",
        action: TextAction(
          label: 'Add',
          icon: Icons.add_rounded,
          onTap: () => context.push(HabitsRoutes.edit),
        ),
      );
}
