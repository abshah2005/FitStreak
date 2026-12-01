import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design/tokens.dart';
import '../../core/ui/ui.dart';

/// The signed-in frame: the four tab branches with the floating nav bar
/// above them.
///
/// Each tab is a `StatefulShellBranch` with its own navigation stack, so
/// switching tabs keeps your scroll position and any open detail screen.
///
/// A `Stack` rather than `Scaffold.bottomNavigationBar`: the bar floats
/// inset from the edges with a shadow, and the screens scroll underneath
/// it. Each screen's scroll view adds `space.scrollBottomInset` so its last
/// row still clears the bar.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<AppNavItem> _items = <AppNavItem>[
    AppNavItem(
      icon: Icons.bolt_outlined,
      selectedIcon: Icons.bolt_rounded,
      label: 'Today',
    ),
    AppNavItem(
      icon: Icons.checklist_outlined,
      selectedIcon: Icons.checklist_rounded,
      label: 'Habits',
    ),
    AppNavItem(
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
      label: 'Progress',
    ),
    AppNavItem(
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  void _onTap(int index) {
    // Tapping the active tab again pops it back to its first screen.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      body: Stack(
        children: <Widget>[
          Positioned.fill(child: navigationShell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppNavBar(
              items: _items,
              currentIndex: navigationShell.currentIndex,
              onSelected: _onTap,
            ),
          ),
        ],
      ),
    );
  }
}
