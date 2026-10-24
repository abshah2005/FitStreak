/// Paths owned by the products feature.
///
/// The feature defines its own paths; `app/router` wires them up. That way
/// screens navigate with `ProductsRoutes.detail(id)` instead of typing
/// string URLs, and a path changes in exactly one place.
abstract final class ProductsRoutes {
  static const String list = '/products';
  static const String detailSegment = ':id';
  static String detail(int id) => '$list/$id';
}
