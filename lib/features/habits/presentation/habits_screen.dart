import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coming_soon_view.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      body: ComingSoonView(
        icon: Icons.checklist_rounded,
        title: 'Habits',
        phase: 'Phase 5',
        accent: Theme.of(context).metrics.habits,
        bullets: const [
          'Create any habit: sleep, reading, prayer, medicine',
          'Pick a target, unit, icon and colour',
          'Tick it off daily',
          'A reminder at the time you choose',
        ],
      ),
    );
  }
}
