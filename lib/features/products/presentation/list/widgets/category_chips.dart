import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../products_filter.dart';
import '../products_list_view_model.dart';

/// Horizontal list of category filters.
///
/// Note how it has its own provider (`productCategoriesProvider`). If the
/// categories request fails, only this strip disappears; the product list
/// still works. Independent pieces of UI get independent state.
class CategoryChips extends ConsumerWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(productCategoriesProvider);
    final selected = ref.watch(productsFilterProvider.select((f) => f.category));

    return SizedBox(
      height: 48,
      child: categories.when(
        loading: () => const SizedBox.shrink(),
        error: (error, stack) => Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => ref.invalidate(productCategoriesProvider),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reload categories'),
          ),
        ),
        data: (items) => ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final category = items[index];
            return FilterChip(
              label: Text(category.name),
              selected: category == selected,
              onSelected: (_) =>
                  ref.read(productsFilterProvider.notifier).selectCategory(category),
            );
          },
        ),
      ),
    );
  }
}
