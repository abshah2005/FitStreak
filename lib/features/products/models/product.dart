import 'package:flutter/foundation.dart';

/// Clean model the products screens work with.
@immutable
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnailUrl,
    required this.imageUrls,
    required this.tags,
    required this.reviews,
    this.brand,
    this.availability,
    this.warranty,
    this.shipping,
    this.returnPolicy,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String thumbnailUrl;
  final List<String> imageUrls;
  final List<String> tags;
  final List<Review> reviews;
  final String? brand;
  final String? availability;
  final String? warranty;
  final String? shipping;
  final String? returnPolicy;

  bool get inStock => stock > 0;
  bool get hasDiscount => discountPercentage >= 1;

  /// Price before discount, for the strikethrough label.
  double get originalPrice =>
      hasDiscount ? price / (1 - discountPercentage / 100) : price;

  /// Images to show on the detail page; never empty if we have a thumbnail.
  List<String> get gallery =>
      imageUrls.isNotEmpty ? imageUrls : [if (thumbnailUrl.isNotEmpty) thumbnailUrl];

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

@immutable
class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    this.date,
  });

  final int rating;
  final String comment;
  final String reviewerName;
  final DateTime? date;
}
