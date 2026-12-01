import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/design/tokens.dart';
import '../../../core/ui/ui.dart';
import '../application/step_tracking_controller.dart';

/// Shown instead of the ring when activity recognition has not been
/// granted.
///
/// Two variants, because they have different single actions: a plain denial
/// can be asked again, a permanent one can only be fixed in system
/// settings. [MessageState] gives both the same designed shape as the empty
/// and error states.
class StepsPermissionView extends ConsumerWidget {
  const StepsPermissionView({super.key, required this.isPermanent});

  final bool isPermanent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(stepTrackingControllerProvider.notifier);

    return MessageState(
      icon: Icons.directions_walk_rounded,
      title: isPermanent ? 'Permission blocked' : 'Count your steps',
      message: isPermanent
          ? 'Activity recognition is turned off for FitStreak and cannot be '
              'asked for again from here. Turn it on in Android settings and '
              'come back.'
          : 'FitStreak reads your phone’s step counter. It needs the '
              'activity recognition permission to do that, and nothing else.',
      accent: context.colors.primary,
      actionLabel: isPermanent ? 'Open settings' : 'Allow',
      onAction: isPermanent ? openAppSettings : controller.requestPermission,
    );
  }
}

/// Shown instead of the ring when this phone has no step sensor at all.
///
/// Not an error: the number simply has to be typed. The field and the save
/// button get the same treatment as any other form in the app.
class StepsManualEntryView extends ConsumerStatefulWidget {
  const StepsManualEntryView({super.key});

  @override
  ConsumerState<StepsManualEntryView> createState() =>
      _StepsManualEntryViewState();
}

class _StepsManualEntryViewState extends ConsumerState<StepsManualEntryView> {
  final TextEditingController _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final steps = int.tryParse(_controller.text.trim());
    if (steps == null || steps < 0) return;
    setState(() => _saving = true);
    await ref
        .read(stepTrackingControllerProvider.notifier)
        .submitManualSteps(steps);
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final space = context.space;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.edit_outlined,
                size: context.shape.iconMedium,
                color: context.colors.amberText,
              ),
              SizedBox(width: space.md),
              Expanded(
                child: Text('No step sensor', style: context.type.title),
              ),
            ],
          ),
          SizedBox(height: space.sm),
          Text(
            'This phone does not have a step counter, so today’s steps '
            'go in by hand.',
            style: context.type.body.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: space.lg),
          AppField(
            controller: _controller,
            label: 'Steps today',
            icon: Icons.directions_walk_rounded,
            keyboardType: TextInputType.number,
            hint: '0',
            onSubmitted: _submit,
          ),
          SizedBox(height: space.lg),
          AppButton(
            label: 'Save',
            isLoading: _saving,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

/// The step section's loading state: a ring-shaped skeleton, so the layout
/// does not shift when the first sensor reading lands.
class StepsLoadingView extends StatelessWidget {
  const StepsLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final space = context.space;
    final shape = context.shape;

    return ShimmerScope(
      child: AppCard(
        tier: CardTier.raised,
        padding: EdgeInsets.symmetric(
          horizontal: space.lg,
          vertical: space.xl,
        ),
        child: Column(
          children: <Widget>[
            SkeletonBox.circle(diameter: shape.heroRingSize),
            SizedBox(height: space.xl),
            Row(
              children: <Widget>[
                for (var i = 0; i < 3; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: space.md),
                  const Expanded(child: _SkeletonStat()),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One placeholder stat under the skeleton ring. Its own widget so the gap
/// between the two lines can read `space.sm` off the context instead of
/// being a literal inside a `const` column.
class _SkeletonStat extends StatelessWidget {
  const _SkeletonStat();

  @override
  Widget build(BuildContext context) => Column(
        children: <Widget>[
          const SkeletonBox.line(width: 48),
          SizedBox(height: context.space.sm),
          const SkeletonBox.line(width: 64),
        ],
      );
}
