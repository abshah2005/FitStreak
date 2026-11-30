import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/coming_soon_view.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Progress')),
      body: ComingSoonView(
        icon: Icons.bar_chart_rounded,
        title: 'Progress',
        phase: 'Phase 7',
        accent: Theme.of(context).metrics.habits,
        bullets: const [
          'Weekly and monthly bar and line charts',
          'Per-habit completion history',
          'Streaks, badges and points',
          'Export a PDF or CSV report',
        ],
      ),
    );
  }
}
