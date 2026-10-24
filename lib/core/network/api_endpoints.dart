/// Endpoints used by the core network layer itself.
///
/// Feature endpoints live inside each feature's API class (e.g.
/// `ProductsApi`), so a feature can be read top to bottom in one folder.
abstract final class ApiEndpoints {
  static const String refreshToken = '/auth/refresh';
}
