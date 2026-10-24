/// `GET /products/{id}` and each item inside `GET /products`.
///
/// Parsing is defensive (`?? default`) because public APIs leave fields out.
/// A missing optional field should never crash a screen.
class ProductDto {
  const ProductDto({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.brand,
    required this.thumbnail,
    required this.images,
    required this.tags,
    required this.availabilityStatus,
    required this.warrantyInformation,
    required this.shippingInformation,
    required this.returnPolicy,
    required this.reviews,
  });

  factory ProductDto.fromJson(Map<String, dynamic> json) => ProductDto(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0,
        discountPercentage: (json['discountPercentage'] as num?)?.toDouble() ?? 0,
        rating: (json['rating'] as num?)?.toDouble() ?? 0,
        stock: (json['stock'] as num?)?.toInt() ?? 0,
        brand: json['brand'] as String?,
        thumbnail: json['thumbnail'] as String? ?? '',
        images: _stringList(json['images']),
        tags: _stringList(json['tags']),
        availabilityStatus: json['availabilityStatus'] as String?,
        warrantyInformation: json['warrantyInformation'] as String?,
        shippingInformation: json['shippingInformation'] as String?,
        returnPolicy: json['returnPolicy'] as String?,
        reviews: (json['reviews'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(ReviewDto.fromJson)
            .toList(),
      );

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;
  final String? availabilityStatus;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? returnPolicy;
  final List<ReviewDto> reviews;

  static List<String> _stringList(Object? value) =>
      (value as List<dynamic>? ?? const <dynamic>[]).whereType<String>().toList();
}

class ReviewDto {
  const ReviewDto({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.date,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) => ReviewDto(
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        comment: json['comment'] as String? ?? '',
        reviewerName: json['reviewerName'] as String? ?? 'Anonymous',
        date: json['date'] as String?,
      );

  final int rating;
  final String comment;
  final String reviewerName;
  final String? date;
}
