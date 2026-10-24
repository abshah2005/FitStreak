import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../../core/network/request_guard.dart';
import '../models/product_category.dart';
import '../models/product.dart';
import '../models/products_page.dart';
import 'mappers/product_mapper.dart';
import 'products_api.dart';

/// The products feature's single source of truth.
///
/// ViewModels call this, never [ProductsApi] directly. The repository:
///   - calls the API
///   - maps DTOs to models
///   - turns every failure into a [Failure] with a safe message
///
/// This is also the seam for testing: mock [ProductsApi] and you can test
/// the mapping and error handling without any network.
class ProductsRepository {
  ProductsRepository(this._api);

  final ProductsApi _api;

  Future<Result<ProductsPage>> getProducts({
    required int skip,
    required int limit,
    String? query,
    String? categorySlug,
  }) =>
      guardRequest(() async {
        final dto = await _api.getProducts(
          skip: skip,
          limit: limit,
          query: query,
          categorySlug: categorySlug,
        );
        return dto.toModel();
      });

  Future<Result<Product>> getProduct(int id) =>
      guardRequest(() async => (await _api.getProduct(id)).toModel());

  Future<Result<List<ProductCategory>>> getCategories() => guardRequest(() async {
        final dtos = await _api.getCategories();
        return dtos.map((c) => c.toModel()).toList(growable: false);
      });
}

final productsRepositoryProvider = Provider<ProductsRepository>(
  (ref) => ProductsRepository(ref.watch(productsApiProvider)),
);
