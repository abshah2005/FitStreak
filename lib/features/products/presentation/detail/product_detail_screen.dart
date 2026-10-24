import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../models/product.dart';
import '../widgets/price_label.dart';
import '../widgets/rating_label.dart';
import 'product_detail_view_model.dart';
import 'widgets/image_gallery.dart';
import 'widgets/review_tile.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productDetailProvider(productId));

    return Scaffold(
      appBar: AppBar(title: Text(product.value?.title ?? 'Product')),
      body: product.when(
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          error: error,
          onRetry: () => ref.invalidate(productDetailProvider(productId)),
        ),
        data: (data) => _ProductDetailBody(product: data),
      ),
    );
  }
}

class _ProductDetailBody extends StatelessWidget {
  const _ProductDetailBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        ImageGallery(productId: product.id, urls: product.gallery),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(product.brand ?? product.category, style: muted),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: PriceLabel(product: product, large: true)),
                  RatingLabel(rating: product.rating),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(
                      product.inStock ? Icons.check_circle_outline : Icons.remove_circle_outline,
                      size: 18,
                    ),
                    label: Text(product.availability ?? (product.inStock ? 'In stock' : 'Out of stock')),
                  ),
                  for (final tag in product.tags) Chip(label: Text(tag)),
                ],
              ),
              const SizedBox(height: 20),
              Text('About', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(product.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 20),
              _InfoRow(icon: Icons.inventory_2_outlined, label: 'Stock', value: '${product.stock} units'),
              if (product.warranty != null)
                _InfoRow(icon: Icons.verified_user_outlined, label: 'Warranty', value: product.warranty!),
              if (product.shipping != null)
                _InfoRow(icon: Icons.local_shipping_outlined, label: 'Shipping', value: product.shipping!),
              if (product.returnPolicy != null)
                _InfoRow(icon: Icons.assignment_return_outlined, label: 'Returns', value: product.returnPolicy!),
              if (product.reviews.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text('Reviews (${product.reviews.length})', style: theme.textTheme.titleMedium),
                const Divider(),
                for (final review in product.reviews) ReviewTile(review: review),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(width: 84, child: Text(label, style: theme.textTheme.labelLarge)),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
