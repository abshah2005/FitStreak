import 'package:flutter/material.dart';

/// A horizontal rule with "or" in the middle, between a form and the
/// third-party sign-in buttons.
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: TextStyle(color: color, fontSize: 13)),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
