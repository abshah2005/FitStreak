import 'package:flutter/foundation.dart';

@immutable
class ProductCategory {
  const ProductCategory({required this.slug, required this.name});

  final String slug;
  final String name;

  @override
  bool operator ==(Object other) => other is ProductCategory && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}
