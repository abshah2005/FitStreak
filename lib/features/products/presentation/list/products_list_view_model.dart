import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/result.dart';
import '../../data/products_repository.dart';
import '../../models/product_category.dart';
import 'products_feed.dart';
import 'products_filter.dart';

/// ViewModel for the products list: first load, refresh, infinite scroll.
///
/// `AsyncNotifier` gives us loading / error / data for the first page for
/// free. `build()` runs again whenever [productsFilterProvider] changes,
/// so search and category filtering need zero extra code here.
class ProductsListViewModel extends AsyncNotifier<ProductsFeed> {
  @override
  Future<ProductsFeed> build() async {
    final filter = ref.watch(productsFilterProvider);

    final result = await ref.read(productsRepositoryProvider).getProducts(
          skip: 0,
          limit: AppConfig.pageSize,
          query: filter.query,
          categorySlug: filter.category?.slug,
        );

    // Failure -> throw -> AsyncError -> full-screen error with retry.
    final page = result.getOrThrow();
    return ProductsFeed(items: page.products, total: page.total);
  }

  /// Called by the screen when the user scrolls near the bottom.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || state.isLoading) return;
    if (!current.hasMore || current.isLoadingMore) return;

    final filter = ref.read(productsFilterProvider);
    state = AsyncData(current.copyWith(isLoadingMore: true, clearLoadMoreError: true));

    final result = await ref.read(productsRepositoryProvider).getProducts(
          skip: current.items.length,
          limit: AppConfig.pageSize,
          query: filter.query,
          categorySlug: filter.category?.slug,
        );

    // The screen may have closed, or the filter changed while we waited
    // (build() already started a fresh list). Either way, drop this page.
    if (!ref.mounted || ref.read(productsFilterProvider) != filter) return;

    state = AsyncData(
      switch (result) {
        Success(:final data) => current.copyWith(
            items: [...current.items, ...data.products],
            total: data.total,
            isLoadingMore: false,
          ),
        Failure(:final error) => current.copyWith(isLoadingMore: false, loadMoreError: error),
      },
    );
  }
}

final productsListViewModelProvider =
    AsyncNotifierProvider.autoDispose<ProductsListViewModel, ProductsFeed>(
  ProductsListViewModel.new,
);

/// Category chips. A plain FutureProvider is enough: read-only, no actions.
final productCategoriesProvider = FutureProvider.autoDispose<List<ProductCategory>>((ref) async {
  final result = await ref.watch(productsRepositoryProvider).getCategories();
  return result.getOrThrow();
});
