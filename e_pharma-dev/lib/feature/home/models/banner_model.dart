import 'json_parsers.dart';

/// Represents a promotional banner item returned by `GET banners/list`.
class BannerModel {
  final int id;
  final String title;
  final String link;
  final String imagePath;
  final String pageKey;
  final bool isMobile;

  const BannerModel({
    required this.id,
    required this.title,
    required this.link,
    required this.imagePath,
    required this.pageKey,
    required this.isMobile,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: JsonParsers.asInt(json['id']),
      title: JsonParsers.asString(json['title']),
      link: JsonParsers.asString(json['link']),
      imagePath: JsonParsers.asString(json['image_path']),
      pageKey: JsonParsers.asString(json['page_key']),
      isMobile: JsonParsers.asBool(json['is_mobile'], defaultValue: true),
    );
  }
}
