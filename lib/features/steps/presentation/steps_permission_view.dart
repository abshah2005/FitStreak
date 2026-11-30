import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/theme/app_theme.dart';
import '../application/step_tracking_controller.dart';

/// Shown instead of the ring when activity recognition hasn't been granted.
class StepsPermissionView extends ConsumerWidget {
  const StepsPermissionView({super.key, required this.isPermanent});

  final bool isPermanent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = theme.metrics.steps;
    final controller = ref.read(stepTrackingControllerProvider.notifier);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.directions_walk_rounded, size: 40, color: color),
            const SizedBox(height: 16),
            Text(
              isPermanent
                  ? 'Step counting needs activity recognition. '
                      "You've denied it permanently — enable it from settings."
                  : 'FitStreak needs the activity recognition permission to count your steps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isPermanent ? openAppSettings : controller.requestPermission,
              child: Text(isPermanent ? 'Open settings' : 'Allow'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of the ring when this phone has no step sensor.
class StepsManualEntryView extends ConsumerStatefulWidget {
  const StepsManualEntryView({super.key});

  @override
  ConsumerState<StepsManualEntryView> createState() => _StepsManualEntryViewState();
}

class _StepsManualEntryViewState extends ConsumerState<StepsManualEntryView> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final steps = int.tryParse(_controller.text);
    if (steps == null || steps < 0) return;
    setState(() => _saving = true);
    await ref.read(stepTrackingControllerProvider.notifier).submitManualSteps(steps);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.metrics.steps;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.edit_rounded, size: 40, color: color),
            const SizedBox(height: 16),
            Text(
              'This phone has no step sensor. Enter today\'s steps by hand.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 160,
              child: TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(hintText: 'Steps today'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
