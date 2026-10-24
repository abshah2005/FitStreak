import 'package:flutter/foundation.dart';

import '../../../../core/error/app_exception.dart';
import '../../models/product.dart';

/// State of the paginated list once the first page has loaded.
///
/// The first load (spinner / full-screen error) is handled by `AsyncValue`.
/// This class covers what happens after: the items so far, and whether a
/// "load more" is running or failed. A failed page 3 shouldn't wipe out
/// pages 1 and 2, so its error lives here instead of in `AsyncError`.
@immutable
class ProductsFeed {
  const ProductsFeed({
    required this.items,
    required this.total,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  final List<Product> items;
  final int total;
  final bool isLoadingMore;
  final AppException? loadMoreError;

  bool get hasMore => items.length < total;
  bool get isEmpty => items.isEmpty;

  ProductsFeed copyWith({
    List<Product>? items,
    int? total,
    bool? isLoadingMore,
    AppException? loadMoreError,
    bool clearLoadMoreError = false,
  }) =>
      ProductsFeed(
        items: items ?? this.items,
        total: total ?? this.total,
        isLoadingMore: isLoadingMore ?? this.isLoadingMore,
        loadMoreError: clearLoadMoreError ? null : loadMoreError ?? this.loadMoreError,
      );
}
