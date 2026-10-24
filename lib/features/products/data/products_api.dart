import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_provider.dart';
import 'dto/category_dto.dart';
import 'dto/product_dto.dart';
import 'dto/products_response_dto.dart';

/// Raw HTTP for the products feature.
///
/// Uses DummyJSON's `/auth/...` prefix, which requires a valid access token.
/// That makes these real protected endpoints, so the refresh-token flow in
/// AuthInterceptor actually gets exercised.
class ProductsApi {
  ProductsApi(this._dio);

  final Dio _dio;

  static const _base = '/auth/products';

  /// Search and category can't be combined on this API, so search wins.
  Future<ProductsResponseDto> getProducts({
    required int skip,
    required int limit,
    String? query,
    String? categorySlug,
  }) async {
    final params = <String, Object>{'skip': skip, 'limit': limit};
    final String path;

    if (query != null && query.isNotEmpty) {
      path = '$_base/search';
      params['q'] = query;
    } else if (categorySlug != null) {
      path = '$_base/category/${Uri.encodeComponent(categorySlug)}';
    } else {
      path = _base;
    }

    final response = await _dio.get<Map<String, dynamic>>(path, queryParameters: params);
    return ProductsResponseDto.fromJson(response.data!);
  }

  Future<ProductDto> getProduct(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('$_base/$id');
    return ProductDto.fromJson(response.data!);
  }

  Future<List<CategoryDto>> getCategories() async {
    final response = await _dio.get<List<dynamic>>('$_base/categories');
    return (response.data ?? const <dynamic>[]).map(CategoryDto.fromJson).toList();
  }
}

final productsApiProvider = Provider<ProductsApi>((ref) => ProductsApi(ref.watch(dioProvider)));
