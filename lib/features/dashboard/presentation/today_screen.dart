import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../habits/habits.dart';
import '../../steps/application/step_tracking_controller.dart';
import '../../steps/models/steps_state.dart';
import '../../steps/presentation/step_ring.dart';
import '../../steps/presentation/steps_permission_view.dart';
import '../../water/presentation/water_section.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepsState = ref.watch(stepTrackingControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Today')),
      body: SingleChildScrollView(
        child: Column(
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
            const WaterSection(),
            const Divider(height: 1),
            const TodayHabitsSection(),
          ],
        ),
      ),
    );
  }
}
