import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:storefront/core/error/app_exception.dart';
import 'package:storefront/core/error/result.dart';
import 'package:storefront/features/products/data/dto/product_dto.dart';
import 'package:storefront/features/products/data/dto/products_response_dto.dart';
import 'package:storefront/features/products/data/products_api.dart';
import 'package:storefront/features/products/data/products_repository.dart';
import 'package:storefront/features/products/models/product.dart';
import 'package:storefront/features/products/models/products_page.dart';

class MockProductsApi extends Mock implements ProductsApi {}

/// Repository tests: no network, no Flutter widgets. We fake the API and
/// check the two things a repository is responsible for:
///   1. DTOs become clean models
///   2. Every kind of failure becomes the right AppException
void main() {
  late MockProductsApi api;
  late ProductsRepository repository;

  setUp(() {
    api = MockProductsApi();
    repository = ProductsRepository(api);
  });

  final productJson = <String, dynamic>{
    'id': 1,
    'title': 'Essence Mascara',
    'description': 'Volumising mascara',
    'category': 'beauty',
    'price': 9.99,
    'discountPercentage': 10,
    'rating': 4.5,
    'stock': 5,
    'brand': 'Essence',
    'thumbnail': 'https://example.com/t.png',
    'images': ['https://example.com/1.png'],
    'tags': ['beauty'],
    'reviews': [
      {'rating': 5, 'comment': 'Great', 'reviewerName': 'Ali', 'date': '2024-05-23T08:56:21.618Z'},
    ],
  };

  DioException dioError(DioExceptionType type, {int? status}) {
    final options = RequestOptions(path: '/auth/products');
    return DioException(
      requestOptions: options,
      type: type,
      response: status == null ? null : Response<dynamic>(requestOptions: options, statusCode: status),
    );
  }

  void stubGetProducts(Future<ProductsResponseDto> Function() answer) {
    when(
      () => api.getProducts(
        skip: any(named: 'skip'),
        limit: any(named: 'limit'),
        query: any(named: 'query'),
        categorySlug: any(named: 'categorySlug'),
      ),
    ).thenAnswer((_) => answer());
  }

  group('getProduct', () {
    test('maps the DTO into a Product model', () async {
      when(() => api.getProduct(1)).thenAnswer((_) async => ProductDto.fromJson(productJson));

      final result = await repository.getProduct(1);

      expect(result, isA<Success<Product>>());
      final product = (result as Success<Product>).data;
      expect(product.title, 'Essence Mascara');
      expect(product.brand, 'Essence');
      expect(product.hasDiscount, isTrue);
      expect(product.reviews.single.date, isNotNull);
    });

    test('404 becomes NotFoundException', () async {
      when(() => api.getProduct(999)).thenThrow(dioError(DioExceptionType.badResponse, status: 404));

      final result = await repository.getProduct(999);

      expect((result as Failure<Product>).error, isA<NotFoundException>());
    });
  });

  group('getProducts', () {
    test('returns the page and total', () async {
      stubGetProducts(
        () async => ProductsResponseDto.fromJson({
          'products': [productJson],
          'total': 194,
          'skip': 0,
          'limit': 20,
        }),
      );

      final result = await repository.getProducts(skip: 0, limit: 20);

      final page = (result as Success<ProductsPage>).data;
      expect(page.products, hasLength(1));
      expect(page.total, 194);
    });

    test('no connection becomes NetworkException', () async {
      stubGetProducts(() => Future.error(dioError(DioExceptionType.connectionError)));

      final result = await repository.getProducts(skip: 0, limit: 20);

      expect((result as Failure<ProductsPage>).error, isA<NetworkException>());
    });

    test('401 becomes UnauthorizedException', () async {
      stubGetProducts(() => Future.error(dioError(DioExceptionType.badResponse, status: 401)));

      final result = await repository.getProducts(skip: 0, limit: 20);

      expect((result as Failure<ProductsPage>).error, isA<UnauthorizedException>());
    });

    test('a broken JSON shape never crashes, it becomes UnknownException', () async {
      // `id` is missing, so ProductDto.fromJson throws a TypeError.
      stubGetProducts(
        () async => ProductsResponseDto.fromJson({
          'products': [
            {'title': 'no id'},
          ],
          'total': 1,
        }),
      );

      final result = await repository.getProducts(skip: 0, limit: 20);

      expect((result as Failure<ProductsPage>).error, isA<UnknownException>());
    });
  });
}
