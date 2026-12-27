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

/// Layout intent: one vertical scroll with three beats. The date, a
/// greeting and the streak pill at the top; the flame step ring set
/// straight on the page with a 64px tabular counter and a hairline stat
/// strip beneath it as the thing the eye lands on; then water and today's
/// habit checklist as two quiet cards below it.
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
              .add(EdgeInsets.only(top: space.xl))
              .add(space.scrollBottomInset),
          children: <Widget>[
            const _TodayGreeting(),
            SizedBox(height: space.xl),
            const _StepSection(),
            SizedBox(height: space.xxl),
            const SectionLabel('Water'),
            const WaterSection(),
            SizedBox(height: space.xxl),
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
      eyebrow: _dateLine(DateTime.now()),
      title: name.isEmpty ? _greeting() : '${_greeting()}, $name',
      trailing: const StreakBadge(),
    );
  }

  /// "Sunday, 27 December". Hand-rolled for the same reason `DayKey`
  /// formats its own `yyyy-MM-dd`: one label does not justify `intl`.
  static String _dateLine(DateTime now) {
    return '${_weekdays[now.weekday - 1]}, ${now.day} '
        '${_months[now.month - 1]}';
  }

  static const List<String> _weekdays = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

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
