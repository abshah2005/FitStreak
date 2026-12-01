import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../application/stats_providers.dart';

/// The streak pill: a flame, the day count, and the word "days".
///
/// Watches [currentStreakProvider], which emits an `int` — so this rebuilds
/// when the streak changes and not when a Firestore snapshot arrives.
///
/// When the number goes *up*, it springs once on `motion.spring` over
/// `motion.celebratory`, gated through [CelebrationGate] so hitting the
/// goal, backgrounding the app and coming back does not replay it. The
/// count itself tweens either way.
class StreakBadge extends ConsumerWidget {
  const StreakBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(currentStreakProvider);
    return _StreakPill(streak: streak);
  }
}

class _StreakPill extends StatefulWidget {
  const _StreakPill({required this.streak});

  final int streak;

  @override
  State<_StreakPill> createState() => _StreakPillState();
}

class _StreakPillState extends State<_StreakPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );

  @override
  void didUpdateWidget(_StreakPill oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.streak <= oldWidget.streak) return;

    // Once per session per streak length: the flame should celebrate day 7
    // the first time it is day 7, not every time the screen is rebuilt.
    if (!CelebrationGate.claim('streak-${widget.streak}')) return;

    final motion = context.motion;
    if (motion.celebratory == Duration.zero) return;

    _controller
      ..duration = motion.celebratory
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final hasStreak = widget.streak > 0;
    final tint = hasStreak ? colors.accent : colors.textSecondary;
    // `tint` draws the border and the halo; `ink` sets the text, and
    // only `ink` is guaranteed to clear 4.5:1 on a light surface.
    final ink = hasStreak ? colors.accentText : colors.textSecondary;

    return ScaleTransition(
      scale: _controller.drive(
        Tween<double>(begin: 0.8, end: 1.0).chain(
          CurveTween(curve: context.motion.spring),
        ),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: space.md, vertical: space.sm),
        decoration: BoxDecoration(
          color: colors.muted(tint),
          borderRadius: shape.radiusPill,
          border: Border.all(color: colors.track(tint), width: shape.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              hasStreak
                  ? Icons.local_fire_department_rounded
                  : Icons.local_fire_department_outlined,
              size: shape.iconSmall,
              color: ink,
            ),
            SizedBox(width: space.xs),
            AnimatedNumber(
              value: widget.streak,
              groupThousands: false,
              style: context.type.numericSmall.copyWith(color: ink),
            ),
            SizedBox(width: space.xs),
            Text(
              widget.streak == 1 ? 'day' : 'days',
              style: context.type.caption.copyWith(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
