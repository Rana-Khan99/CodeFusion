import 'json_parsers.dart';

/// Represents a product category item returned by `GET categories`.
class CategoryModel {
  final int id;
  final String name;
  final String formattedName;
  final String slug;
  final String image;
  final bool isFeatured;
  final bool isMenu;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.formattedName,
    required this.slug,
    required this.image,
    required this.isFeatured,
    required this.isMenu,
  });

  /// Returns `true` when the category thumbnail URL points to an SVG file.
  bool get isSvg {
    if (image.isEmpty) return false;
    final path = Uri.tryParse(image)?.path ?? image;
    return path.toLowerCase().endsWith('.svg');
  }

  String get displayName =>
      formattedName.isNotEmpty ? formattedName : name;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final name = JsonParsers.asString(json['name']);
    final formatted = JsonParsers.asString(json['formatted_name']);

    return CategoryModel(
      id: JsonParsers.asInt(json['id']),
      name: name,
      formattedName: formatted.isNotEmpty ? formatted : name,
      slug: JsonParsers.asString(json['slug']),
      image: JsonParsers.asString(json['image']),
      isFeatured: JsonParsers.asBool(json['is_featured']),
      isMenu: JsonParsers.asBool(json['is_menu']),
    );
  }
}
