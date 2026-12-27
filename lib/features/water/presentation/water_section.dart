import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../../../core/validation/validators.dart';
import '../../profile/application/user_profile_providers.dart';
import '../application/water_providers.dart';
import '../models/water_entry.dart';

/// Today's water: the running total over a blue progress track, one-tap
/// cup buttons, a custom amount, and the day's entries with undo.
///
/// Still reads straight from the live streams — the day document is the
/// source of truth and nothing is cached here. What changed is that the
/// three parts are now three widgets, so logging a cup rebuilds the ring
/// and the history, and typing in the custom-amount sheet rebuilds neither.
class WaterSection extends StatelessWidget {
  const WaterSection({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const _WaterSummary(),
          SizedBox(height: space.xl),
          const _CupButtons(),
          const _WaterHistory(),
        ],
      ),
    );
  }
}

/// The running total, the goal, and a progress track.
class _WaterSummary extends ConsumerWidget {
  const _WaterSummary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    final totalMl = ref.watch(waterTotalMlProvider).value ?? 0;
    final goalMl = ref.watch(
          userProfileProvider.select((profile) => profile.value?.waterGoalMl),
        ) ??
        AppConfig.fallbackWaterGoalMl;

    final progress = goalMl <= 0 ? 0.0 : totalMl / goalMl;
    final met = totalMl >= goalMl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: <Widget>[
                  AnimatedNumber(
                    value: totalMl,
                    style: context.type.numericLarge,
                  ),
                  SizedBox(width: space.sm),
                  Flexible(
                    child: Text(
                      '/ ${AnimatedNumber.formatInt(goalMl)} ml',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.label.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Done is a word plus an icon, never the bar's colour alone.
            AnimatedSwitcher(
              duration: motion.standard,
              switchInCurve: motion.enter,
              switchOutCurve: motion.exit,
              child: met
                  ? Row(
                      key: const ValueKey<bool>(true),
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.check_circle_rounded,
                          size: shape.iconSmall,
                          color: colors.successText,
                        ),
                        SizedBox(width: space.xs),
                        Text(
                          'Goal reached',
                          style: context.type.label.copyWith(
                            color: colors.successText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      key: const ValueKey<bool>(false),
                      '${(progress * 100).clamp(0, 100).round()}%',
                      style: context.type.label.copyWith(
                        color: colors.waterText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
        ),
        SizedBox(height: space.md),
        ProgressBar(
          value: progress,
          color: met ? colors.success : colors.water,
          semanticLabel: 'Water today',
        ),
      ],
    );
  }
}

/// The one-tap amounts plus the custom-amount button.
class _CupButtons extends ConsumerWidget {
  const _CupButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final isPending = ref.watch(
      waterActionControllerProvider.select((state) => state.isPending),
    );

    // The action controller's error surfaces inline rather than as a
    // SnackBar: the brief rules SnackBars out, and an error about a tap
    // belongs next to the button that was tapped.
    final error = ref.watch(
      waterActionControllerProvider.select((state) => state.error),
    );

    void log(int amount) =>
        ref.read(waterActionControllerProvider.notifier).logCup(amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (final size in AppConfig.waterCupSizesMl) ...<Widget>[
              Expanded(
                child: AppChip(
                  label: '+$size',
                  onTap: isPending ? null : () => log(size),
                ),
              ),
              SizedBox(width: space.sm),
            ],
            AppIconButton(
              icon: Icons.add_rounded,
              tooltip: 'Custom amount',
              color: context.colors.textPrimary,
              background: context.colors.surfaceAlt,
              onPressed: isPending ? null : () => _promptCustomAmount(context, ref),
            ),
          ],
        ),
        FieldError(message: error?.message),
      ],
    );
  }

  Future<void> _promptCustomAmount(BuildContext context, WidgetRef ref) async {
    final amount = await showAppSheet<int>(
      context: context,
      builder: (sheetContext) => const _CustomAmountSheet(),
    );
    if (amount == null) return;
    await ref.read(waterActionControllerProvider.notifier).logCup(amount);
  }
}

/// A bottom sheet rather than an `AlertDialog`: it is a single field, and a
/// sheet puts it above the keyboard instead of behind it.
class _CustomAmountSheet extends StatefulWidget {
  const _CustomAmountSheet();

  @override
  State<_CustomAmountSheet> createState() => _CustomAmountSheetState();
}

class _CustomAmountSheetState extends State<_CustomAmountSheet> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('Log water', style: context.type.title),
          SizedBox(height: space.lg),
          AppField(
            controller: _controller,
            label: 'Amount',
            icon: Icons.water_drop_outlined,
            keyboardType: TextInputType.number,
            suffixText: 'ml',
            hint: '330',
            validator: Validators.waterAmountMl,
            onSubmitted: _submit,
          ),
          SizedBox(height: space.lg),
          AppButton(label: 'Log it', onPressed: _submit),
        ],
      ),
    );
  }
}

/// Today's entries with undo. Collapses to nothing when there are none, so
/// the card shrinks instead of showing an empty heading.
class _WaterHistory extends ConsumerWidget {
  const _WaterHistory();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final space = context.space;
    final entries =
        ref.watch(waterEntriesProvider).value ?? const <WaterEntry>[];
    final isPending = ref.watch(
      waterActionControllerProvider.select((state) => state.isPending),
    );

    return AnimatedSize(
      duration: context.motion.standard,
      curve: context.motion.inPlace,
      alignment: Alignment.topCenter,
      child: entries.isEmpty
          ? const SizedBox(width: double.infinity)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SizedBox(height: space.lg),
                Divider(height: context.shape.hairline),
                SizedBox(height: space.sm),
                for (var i = 0; i < entries.length; i++)
                  StaggeredEntrance(
                    key: ValueKey<String>(entries[i].id),
                    index: i,
                    child: _WaterEntryRow(
                      entry: entries[i],
                      onUndo: isPending
                          ? null
                          : () => ref
                              .read(waterActionControllerProvider.notifier)
                              .undo(entries[i]),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _WaterEntryRow extends StatelessWidget {
  const _WaterEntryRow({required this.entry, required this.onUndo});

  final WaterEntry entry;
  final VoidCallback? onUndo;

  /// Hand-rolled `HH:mm` rather than pulling in `intl` for one label — the
  /// same call `DayKey` makes for `yyyy-MM-dd`.
  static String _formatTime(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: space.xs / 2),
      child: Row(
        children: <Widget>[
          Container(
            width: space.sm - 2,
            height: space.sm - 2,
            decoration: BoxDecoration(
              color: colors.water,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: space.md),
          Expanded(
            child: Text(
              '${AnimatedNumber.formatInt(entry.amountMl)} ml',
              style: context.type.bodyStrong,
            ),
          ),
          Text(
            _formatTime(entry.loggedAt),
            style: context.type.label.copyWith(
              color: colors.textSecondary,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(width: space.xs),
          AppIconButton(
            icon: Icons.undo_rounded,
            tooltip: 'Undo',
            onPressed: onUndo,
          ),
        ],
      ),
    );
  }
}
