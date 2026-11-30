import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coming_soon_view.dart';
import '../../steps/application/step_tracking_controller.dart';
import '../../steps/models/steps_state.dart';
import '../../steps/presentation/step_ring.dart';
import '../../steps/presentation/steps_permission_view.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsState = ref.watch(stepTrackingControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: Column(
        children: [
          SizedBox(
            height: 320,
            child: switch (stepsState) {
              StepsLoading() => const Center(child: CircularProgressIndicator()),
              StepsPermissionRequired(isPermanent: final permanent) =>
                StepsPermissionView(isPermanent: permanent),
              StepsUnavailable() => const StepsManualEntryView(),
              StepsReady() => StepRing(state: stepsState),
            },
          ),
          const Divider(height: 1),
          Expanded(
            child: ComingSoonView(
              icon: Icons.local_drink_rounded,
              title: 'Water & habits',
              phase: 'Phases 4-5',
              accent: Theme.of(context).metrics.water,
              bullets: const [
                'One-tap water logging with undo',
                "Today's habit checklist",
              ],
            ),
          ),
        ],
      ),
    );
  }
}
