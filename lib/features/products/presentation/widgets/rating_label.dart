import 'package:flutter/material.dart';

class RatingLabel extends StatelessWidget {
  const RatingLabel({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFB300)),
        const SizedBox(width: 2),
        Text(rating.toStringAsFixed(1), style: theme.textTheme.labelLarge),
      ],
    );
  }
}
