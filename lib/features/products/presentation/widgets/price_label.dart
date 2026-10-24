import 'package:flutter/material.dart';

import '../../models/product.dart';

/// Shared by the list tile and the detail page, so it lives one level up
/// in `presentation/widgets/` instead of inside `list/` or `detail/`.
class PriceLabel extends StatelessWidget {
  const PriceLabel({super.key, required this.product, this.large = false});

  final Product product;
  final bool large;

  static String format(double value) => '\$${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priceStyle = (large ? theme.textTheme.headlineSmall : theme.textTheme.titleMedium)
        ?.copyWith(fontWeight: FontWeight.w700, color: theme.colorScheme.primary);

    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(format(product.price), style: priceStyle),
        if (product.hasDiscount) ...[
          Text(
            format(product.originalPrice),
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            '-${product.discountPercentage.round()}%',
            style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.tertiary),
          ),
        ],
      ],
    );
  }
}
