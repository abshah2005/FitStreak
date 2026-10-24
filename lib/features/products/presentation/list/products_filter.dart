import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/product_category.dart';

/// What the user is currently looking for. Search text OR a category.
@immutable
class ProductsFilter {
  const ProductsFilter({this.query = '', this.category});

  final String query;
  final ProductCategory? category;

  bool get isSearching => query.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      other is ProductsFilter && other.query == query && other.category == category;

  @override
  int get hashCode => Object.hash(query, category);
}

/// Holds the filter separately from the list on purpose.
///
/// ProductsListViewModel `ref.watch`es this provider. Whenever the filter
/// changes, Riverpod rebuilds the list automatically from page one. Nobody
/// has to remember to call "reload": that's the reactive part.
class ProductsFilterController extends Notifier<ProductsFilter> {
  @override
  ProductsFilter build() => const ProductsFilter();

  /// Typing a search clears the category (the API can't combine them).
  void search(String text) {
    final query = text.trim();
    if (query == state.query) return;
    state = ProductsFilter(query: query, category: query.isEmpty ? state.category : null);
  }

  /// Picking a category clears the search. Tapping the same one again
  /// deselects it.
  void selectCategory(ProductCategory? category) {
    final next = category == state.category ? null : category;
    state = ProductsFilter(category: next);
  }
}

final productsFilterProvider =
    NotifierProvider.autoDispose<ProductsFilterController, ProductsFilter>(
  ProductsFilterController.new,
);
