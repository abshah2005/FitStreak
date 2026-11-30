import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/validation/validators.dart';
import '../../profile/application/user_profile_providers.dart';
import '../application/water_providers.dart';
import '../models/water_entry.dart';

/// Today's water tracker: a progress ring, one-tap cup buttons, a custom
/// amount, and the day's entry history with undo.
///
/// Reads its data straight from the live streams ([waterTotalMlProvider],
/// [waterEntriesProvider]) rather than caching anything itself — the day
/// document is the source of truth and Firestore's offline cache is what
/// makes "two quick taps offline both land" work.
class WaterSection extends ConsumerWidget {
  const WaterSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = theme.metrics.water;
    final totalMl = ref.watch(waterTotalMlProvider).value ?? 0;
    final goalMl = ref.watch(userProfileProvider).value?.waterGoalMl ??
        AppConfig.fallbackWaterGoalMl;
    final entries = ref.watch(waterEntriesProvider).value ?? const <WaterEntry>[];
    final isPending = ref.watch(waterActionControllerProvider).isPending;

    ref.listen(waterActionControllerProvider, (previous, next) {
      final error = next.error;
      if (error == null) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      ref.read(waterActionControllerProvider.notifier).clearError();
    });

    final progress = goalMl <= 0 ? 0.0 : (totalMl / goalMl).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        backgroundColor: color.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                    Icon(Icons.water_drop_rounded, color: color, size: 26),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalMl ml',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(color: color, fontWeight: FontWeight.bold),
                    ),
                    Text('of $goalMl ml', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final size in AppConfig.waterCupSizesMl)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: OutlinedButton(
                      onPressed:
                          isPending ? null : () => ref.read(waterActionControllerProvider.notifier).logCup(size),
                      style: OutlinedButton.styleFrom(foregroundColor: color, side: BorderSide(color: color)),
                      child: Text('+$size ml'),
                    ),
                  ),
                ),
              IconButton.filledTonal(
                onPressed: isPending ? null : () => _promptCustomAmount(context, ref),
                icon: const Icon(Icons.add),
                tooltip: 'Custom amount',
              ),
            ],
          ),
          if (entries.isNotEmpty) ...[
            const Divider(height: 24),
            Align(
              alignment: Alignment.centerLeft,
              child: Text("Today's entries", style: theme.textTheme.labelLarge),
            ),
            for (final entry in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.local_drink_rounded, color: color),
                title: Text('${entry.amountMl} ml'),
                subtitle: Text(_formatTime(entry.loggedAt)),
                trailing: IconButton(
                  icon: const Icon(Icons.undo_rounded),
                  tooltip: 'Undo',
                  onPressed:
                      isPending ? null : () => ref.read(waterActionControllerProvider.notifier).undo(entry),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _promptCustomAmount(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom amount'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(suffixText: 'ml'),
            validator: Validators.waterAmountMl,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, int.parse(controller.text.trim()));
              }
            },
            child: const Text('Log'),
          ),
        ],
      ),
    );

    if (amount != null) {
      await ref.read(waterActionControllerProvider.notifier).logCup(amount);
    }
  }

  /// Hand-rolled `HH:mm` rather than pulling in `intl` for one label — the
  /// same call `DayKey` makes for `yyyy-MM-dd`.
  static String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
}
