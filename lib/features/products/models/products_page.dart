import 'package:flutter/foundation.dart';

import 'product.dart';

/// One page of results plus the total count, so the UI knows if there's more.
@immutable
class ProductsPage {
  const ProductsPage({required this.products, required this.total});

  final List<Product> products;
  final int total;
}
