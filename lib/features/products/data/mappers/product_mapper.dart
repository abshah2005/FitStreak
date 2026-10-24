import '../../models/product_category.dart';
import '../../models/product.dart';
import '../../models/products_page.dart';
import '../dto/category_dto.dart';
import '../dto/product_dto.dart';
import '../dto/products_response_dto.dart';

extension ProductDtoMapper on ProductDto {
  Product toModel() => Product(
        id: id,
        title: title,
        description: description,
        category: category,
        price: price,
        discountPercentage: discountPercentage,
        rating: rating,
        stock: stock,
        thumbnailUrl: thumbnail,
        imageUrls: images,
        tags: tags,
        brand: brand,
        availability: availabilityStatus,
        warranty: warrantyInformation,
        shipping: shippingInformation,
        returnPolicy: returnPolicy,
        reviews: reviews.map((r) => r.toModel()).toList(growable: false),
      );
}

extension ReviewDtoMapper on ReviewDto {
  Review toModel() => Review(
        rating: rating,
        comment: comment,
        reviewerName: reviewerName,
        date: date == null ? null : DateTime.tryParse(date!),
      );
}

extension ProductsResponseDtoMapper on ProductsResponseDto {
  ProductsPage toModel() => ProductsPage(
        products: products.map((p) => p.toModel()).toList(growable: false),
        total: total,
      );
}

extension CategoryDtoMapper on CategoryDto {
  ProductCategory toModel() => ProductCategory(slug: slug, name: name);
}
