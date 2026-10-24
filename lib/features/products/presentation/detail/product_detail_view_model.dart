import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../data/products_repository.dart';
import '../../models/product.dart';

/// ViewModel for the detail screen.
///
/// The screen is read-only (no buttons that change data), so a
/// `FutureProvider.family` is the whole ViewModel. No class needed.
///
/// When the screen grows actions (add to cart, favourite), upgrade this to
/// an `AsyncNotifier` with a constructor argument:
///
/// ```dart
/// class ProductDetailViewModel extends AsyncNotifier<Product> {
///   ProductDetailViewModel(this.productId);
///   final int productId;
///   @override
///   Future<Product> build() async => ...;
///   Future<void> toggleFavourite() async { ... }
/// }
/// final productDetailViewModelProvider = AsyncNotifierProvider.autoDispose
///     .family<ProductDetailViewModel, Product, int>(ProductDetailViewModel.new);
/// ```
///
/// `.family` = one independent state per product id.
/// `.autoDispose` = freed from memory when the screen closes.
final productDetailProvider = FutureProvider.autoDispose.family<Product, int>((ref, id) async {
  final result = await ref.watch(productsRepositoryProvider).getProduct(id);
  return result.getOrThrow();
});
