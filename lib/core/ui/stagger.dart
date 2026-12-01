import 'package:flutter/material.dart';

import '../design/tokens.dart';

/// Fades and slides one list item in, offset by its index.
///
/// 12px up plus a fade over `motion.standard`, delayed by
/// `motion.staggerDelay(index)` — 40ms per item, capped at 300ms total, so a
/// three-item list feels deliberate and a forty-item list does not crawl.
///
/// One controller drives both the fade and the slide, which is the case the
/// restraint rules reserve an explicit `AnimationController` for. It is
/// disposed in [dispose].
///
/// Plays once per mount. Scrolling a `ListView.builder` back and forth does
/// not re-run it for the same row because the element is reused.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
  });

  final int index;
  final Widget child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this);

  bool _started = false;

  /// `SlideTransition` takes a fraction of the child's own height, so the
  /// 12px in the spec is expressed as a fraction. For a 70-80px habit row
  /// 0.12 lands within a pixel of 12 — pinning it to an exact pixel count
  /// would mean a `LayoutBuilder` per row for no visible difference.
  static const double _slideFraction = 0.12;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    _controller.duration = motion.standard;

    if (_started) return;
    _started = true;

    // Reduced motion: nothing travels and nothing waits its turn, so the
    // row is simply there.
    if (motion.standard == Duration.zero) {
      _controller.value = 1;
      return;
    }

    final delay = motion.staggerDelay(widget.index);
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      Future<void>.delayed(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: _controller,
      curve: context.motion.enter,
    );

    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: curved.drive(
          Tween<Offset>(
            begin: const Offset(0, _slideFraction),
            end: Offset.zero,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
