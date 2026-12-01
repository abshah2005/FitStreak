import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../profile/application/user_profile_providers.dart';
import '../../stats/application/stats_providers.dart';
import '../../stats/presentation/widgets/bar_chart.dart';

/// Layout intent: the range switch at the top, then four headline numbers,
/// then the steps bar chart with the goal as a dashed amber rule, then
/// water and habit completion. Switching week/month slides the segmented
/// fill and re-grows the bars — the chart redraws rather than morphing.
///
/// Three things animate: the segmented indicator sliding, the bars growing
/// from zero, and the summary numbers tweening.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(rangeLogsProvider);

    return AppScreen(
      title: 'Progress',
      subtitle: 'How the last few days went',
      body: AsyncStateSwitcher(
        stateKey: switch (logsAsync) {
          AsyncError() => 'error',
          AsyncLoading(hasValue: false) => 'loading',
          _ => 'data',
        },
        child: switch (logsAsync) {
          AsyncError(:final error) => ErrorState(
              error: error,
              onRetry: () => ref.invalidate(rangeLogsProvider),
            ),
          AsyncLoading(hasValue: false) => const _ProgressSkeleton(),
          _ => const _ProgressBody(),
        },
      ),
    );
  }
}

class _ProgressBody extends StatelessWidget {
  const _ProgressBody();

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return ListView(
      padding: space.pageGutter.add(space.scrollBottomInset),
      children: <Widget>[
        const _RangeSwitch(),
        SizedBox(height: space.xl),
        const _SummaryGrid(),
        SizedBox(height: space.xl),
        const SectionLabel('Steps'),
        const _StepsChartCard(),
        SizedBox(height: space.xl),
        const SectionLabel('Water'),
        const _WaterChartCard(),
        SizedBox(height: space.xl),
        const SectionLabel('Habits'),
        const _HabitsChartCard(),
      ],
    );
  }
}

class _RangeSwitch extends ConsumerWidget {
  const _RangeSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) => SegmentedChips<StatsRange>(
        values: StatsRange.values,
        selected: ref.watch(statsRangeProvider),
        labelOf: (range) => range.label,
        onChanged: (range) =>
            ref.read(statsRangeProvider.notifier).set(range),
      );
}

/// Four headline numbers. Reads [rangeSummaryProvider], which recomputes
/// only when the underlying logs change — the four tiles do not each sum
/// the range in their own build.
class _SummaryGrid extends ConsumerWidget {
  const _SummaryGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(rangeSummaryProvider);
    final space = context.space;
    final colors = context.colors;

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatTile(
                icon: Icons.directions_walk_rounded,
                label: 'Daily average',
                value: summary.averageSteps,
                unit: 'steps',
                accent: colors.primary,
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: StatTile(
                icon: Icons.trending_up_rounded,
                label: 'Best day',
                value: summary.bestDaySteps,
                unit: 'steps',
                accent: colors.accentText,
              ),
            ),
          ],
        ),
        SizedBox(height: space.md),
        Row(
          children: <Widget>[
            Expanded(
              child: StatTile(
                icon: Icons.verified_outlined,
                label: 'Goal met',
                value: summary.daysGoalMet,
                unit: 'days',
                accent: colors.successText,
              ),
            ),
            SizedBox(width: space.md),
            Expanded(
              child: StatTile(
                icon: Icons.checklist_rounded,
                label: 'Habits done',
                value: summary.habitCompletionRate * 100,
                fractionDigits: 0,
                unit: '%',
                accent: colors.amberText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepsChartCard extends ConsumerWidget {
  const _StepsChartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(rangePointsProvider);
    final goal = ref.watch(
          userProfileProvider.select((profile) => profile.value?.stepGoal),
        ) ??
        AppConfig.defaultStepGoal;

    if (points.isEmpty) return const _NoDataCard(metric: 'steps');

    return _ChartCard(
      legend: 'Goal ${AnimatedNumber.formatInt(goal)}',
      legendColor: context.colors.amberText,
      child: AnimatedBarChart(
        goal: goal.toDouble(),
        data: <BarDatum>[
          for (var i = 0; i < points.length; i++)
            BarDatum(
              label: _dayLabel(points[i].day.weekday),
              value: points[i].steps.toDouble(),
              highlight: i == points.length - 1,
            ),
        ],
      ),
    );
  }
}

class _WaterChartCard extends ConsumerWidget {
  const _WaterChartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(rangePointsProvider);
    final goal = ref.watch(
          userProfileProvider.select((profile) => profile.value?.waterGoalMl),
        ) ??
        AppConfig.fallbackWaterGoalMl;

    if (points.isEmpty) return const _NoDataCard(metric: 'water');

    return _ChartCard(
      legend: 'Goal ${AnimatedNumber.formatInt(goal)} ml',
      legendColor: context.colors.amberText,
      child: AnimatedBarChart(
        goal: goal.toDouble(),
        height: context.space.xxxl * 2,
        data: <BarDatum>[
          for (var i = 0; i < points.length; i++)
            BarDatum(
              label: _dayLabel(points[i].day.weekday),
              value: points[i].waterMl.toDouble(),
              highlight: i == points.length - 1,
            ),
        ],
      ),
    );
  }
}

class _HabitsChartCard extends ConsumerWidget {
  const _HabitsChartCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(rangePointsProvider);
    if (points.isEmpty || points.last.habitCount == 0) {
      return const _NoDataCard(metric: 'habits');
    }

    final total = points.last.habitCount;

    return _ChartCard(
      legend: 'Out of $total a day',
      legendColor: context.colors.primary,
      child: AnimatedBarChart(
        goal: total.toDouble(),
        height: context.space.xxxl * 2,
        data: <BarDatum>[
          for (var i = 0; i < points.length; i++)
            BarDatum(
              label: _dayLabel(points[i].day.weekday),
              value: points[i].habitsDone.toDouble(),
              highlight: i == points.length - 1,
            ),
        ],
      ),
    );
  }
}

/// Weekday initial. The painter labels only every nth bar on a 30-day
/// range, so repeated initials never end up adjacent.
String _dayLabel(int weekday) =>
    const <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'][weekday - 1];

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.child,
    required this.legend,
    required this.legendColor,
  });

  final Widget child;
  final String legend;
  final Color legendColor;

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              // A dashed swatch, matching how the goal line is drawn, so
              // the legend is readable without relying on its colour.
              _DashSwatch(colour: legendColor),
              SizedBox(width: space.sm),
              Text(
                legend,
                style: context.type.caption.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: space.lg),
          child,
        ],
      ),
    );
  }
}

class _DashSwatch extends StatelessWidget {
  const _DashSwatch({required this.colour});

  final Color colour;

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    return Row(
      children: <Widget>[
        for (var i = 0; i < 3; i++) ...<Widget>[
          if (i > 0) SizedBox(width: space.xs / 2),
          Container(
            width: space.xs,
            height: context.shape.hairline * 1.5,
            color: colour,
          ),
        ],
      ],
    );
  }
}

class _NoDataCard extends StatelessWidget {
  const _NoDataCard({required this.metric});

  final String metric;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return AppCard(
      tier: CardTier.outlined,
      child: Row(
        children: <Widget>[
          Icon(
            Icons.show_chart_rounded,
            size: context.shape.iconMedium,
            color: colors.textSecondary,
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Text(
              'Nothing logged for $metric yet. Come back after a day or two.',
              style: context.type.body.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSkeleton extends StatelessWidget {
  const _ProgressSkeleton();

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return ShimmerScope(
      child: ListView(
        padding: space.pageGutter.add(space.scrollBottomInset),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          SkeletonBox(height: context.shape.minTapTarget),
          SizedBox(height: space.xl),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(height: space.xxxl * 2)),
              SizedBox(width: space.md),
              Expanded(child: SkeletonBox(height: space.xxxl * 2)),
            ],
          ),
          SizedBox(height: space.md),
          Row(
            children: <Widget>[
              Expanded(child: SkeletonBox(height: space.xxxl * 2)),
              SizedBox(width: space.md),
              Expanded(child: SkeletonBox(height: space.xxxl * 2)),
            ],
          ),
          SizedBox(height: space.xl),
          SkeletonBox(height: space.xxxl * 4),
        ],
      ),
    );
  }
}
