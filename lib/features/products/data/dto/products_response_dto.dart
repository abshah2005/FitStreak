import 'product_dto.dart';

/// Paginated list envelope: `{ products: [...], total, skip, limit }`.
class ProductsResponseDto {
  const ProductsResponseDto({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductsResponseDto.fromJson(Map<String, dynamic> json) => ProductsResponseDto(
        products: (json['products'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ProductDto.fromJson)
            .toList(),
        total: (json['total'] as num?)?.toInt() ?? 0,
        skip: (json['skip'] as num?)?.toInt() ?? 0,
        limit: (json['limit'] as num?)?.toInt() ?? 0,
      );

  final List<ProductDto> products;
  final int total;
  final int skip;
  final int limit;
}
