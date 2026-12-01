import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'pressable.dart';

@immutable
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// The bottom navigation bar, with a pill indicator that slides between
/// tabs and icons that cross-fade between their outline and filled forms.
///
/// Not `NavigationBar`: Material's indicator pops in and out at the
/// destination rather than travelling, which is the single clearest tell
/// that an app is using stock components.
///
/// Floats above the content on a `surfaceElevated` bar with the raised
/// shadow, so the screens behind it scroll under a real object.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;

    // -1..1 across the track. With one item the expression would divide by
    // zero, so it is special-cased even though the app always has four.
    final alignX = items.length < 2
        ? 0.0
        : (currentIndex / (items.length - 1)) * 2 - 1;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        space.lg,
        0,
        space.lg,
        space.md + MediaQuery.viewPaddingOf(context).bottom / 2,
      ),
      child: Container(
        padding: EdgeInsets.all(space.sm),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: shape.radiusPill,
          border: Border.all(color: colors.border, width: shape.hairline),
          boxShadow: context.elevation.raised,
        ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: AnimatedAlign(
                duration: motion.standard,
                curve: motion.inPlace,
                alignment: Alignment(alignX, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / items.length,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.primaryMuted,
                      borderRadius: shape.radiusPill,
                    ),
                  ),
                ),
              ),
            ),
            Row(
              children: <Widget>[
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: _NavTab(
                      item: items[i],
                      selected: i == currentIndex,
                      onTap: () => onSelected(i),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Its own widget rather than a helper method so Flutter can skip the three
/// tabs whose `selected` did not change when the fourth one's did.
class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final shape = context.shape;
    final motion = context.motion;
    final tint = selected ? colors.primary : colors.textSecondary;

    return Pressable(
      onTap: onTap,
      borderRadius: shape.radiusPill,
      semanticLabel: item.label,
      enforceMinTapTarget: false,
      child: SizedBox(
        height: shape.minTapTarget,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Keyed on the icon so the switcher actually swaps when the
            // outline form becomes the filled one.
            AnimatedSwitcher(
              duration: motion.micro,
              switchInCurve: motion.enter,
              switchOutCurve: motion.exit,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: animation, child: child),
              ),
              child: Icon(
                selected ? item.selectedIcon : item.icon,
                key: ValueKey<bool>(selected),
                size: shape.iconMedium,
                color: tint,
              ),
            ),
            SizedBox(height: space.xs / 2),
            AnimatedDefaultTextStyle(
              duration: motion.micro,
              curve: motion.inPlace,
              style: context.type.caption.copyWith(
                color: tint,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              child: Text(item.label),
            ),
          ],
        ),
      ),
    );
  }
}
