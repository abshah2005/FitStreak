import 'package:flutter/material.dart';

import '../design/tokens.dart';
import 'app_card.dart';

/// Rows that belong together, on one card, divided by inset hairlines.
///
/// The habit list, today's checklist and the profile's detail rows all use
/// it: one surface with quiet separators reads as a single list, where a
/// separate card per row reads as a stack of notifications.
class GroupedList extends StatelessWidget {
  const GroupedList({
    super.key,
    required this.children,
    this.dividerIndent,
  });

  final List<Widget> children;

  /// Where the divider starts, measured from the card's left edge — set it
  /// to the text column's offset so the line runs under the words, not
  /// under the icons. Defaults to the card padding.
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;
    final hairline = context.shape.hairline;
    final indent = dividerIndent ?? space.lg + space.xs;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0)
              Divider(
                height: hairline,
                thickness: hairline,
                indent: indent,
                color: colors.border,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}
