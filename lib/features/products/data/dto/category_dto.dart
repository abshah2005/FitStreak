/// `GET /products/categories` returns `[{ slug, name, url }, ...]`.
/// Older API versions returned plain strings, so we accept both.
class CategoryDto {
  const CategoryDto({required this.slug, required this.name});

  factory CategoryDto.fromJson(Object? json) {
    if (json is String) return CategoryDto(slug: json, name: json);
    final map = json as Map<String, dynamic>;
    final slug = map['slug'] as String;
    return CategoryDto(slug: slug, name: map['name'] as String? ?? slug);
  }

  final String slug;
  final String name;
}
