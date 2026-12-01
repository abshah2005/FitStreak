import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// A hairline with "or" in the middle, between a form and the third-party
/// sign-in buttons. The rules fade out towards the label so the join is not
/// a hard stop.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final space = context.space;

    return Row(
      children: <Widget>[
        Expanded(child: _FadingRule(colors: colors, towardsEnd: true)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: space.md),
          child: Text(
            'or',
            style: context.type.caption.copyWith(color: colors.textSecondary),
          ),
        ),
        Expanded(child: _FadingRule(colors: colors, towardsEnd: false)),
      ],
    );
  }
}

class _FadingRule extends StatelessWidget {
  const _FadingRule({required this.colors, required this.towardsEnd});

  final AppColors colors;

  /// True for the rule on the left, which fades *into* the label.
  final bool towardsEnd;

  @override
  Widget build(BuildContext context) {
    final stops = <Color>[
      colors.border.withValues(alpha: 0),
      colors.border,
    ];

    return SizedBox(
      height: context.shape.hairline,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: towardsEnd ? stops : stops.reversed.toList(),
          ),
        ),
      ),
    );
  }
}
