import 'json_parsers.dart';

/// Lightweight product card model parsed from `GET products` (card-only fields).
class ProductModel {
  final int id;
  final String name;
  final String formattedName;
  final String image;
  final String modifiedImage;
  final double price;
  final double discountedPrice;
  final double discountPercentage;
  final String strengthInfo;
  final String companyInfo;
  final bool prescriptionRequired;
  final bool isBestSelling;
  final bool isOrderable;

  const ProductModel({
    required this.id,
    required this.name,
    required this.formattedName,
    required this.image,
    required this.modifiedImage,
    required this.price,
    required this.discountedPrice,
    required this.discountPercentage,
    required this.strengthInfo,
    required this.companyInfo,
    required this.prescriptionRequired,
    required this.isBestSelling,
    required this.isOrderable,
  });

  String get displayName =>
      formattedName.isNotEmpty ? formattedName : name;

  String get displayImage =>
      modifiedImage.isNotEmpty ? modifiedImage : image;

  bool get hasDiscount =>
      discountPercentage > 0 && discountedPrice > 0 && discountedPrice < price;

  double get effectivePrice =>
      discountedPrice > 0 ? discountedPrice : price;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final name = JsonParsers.asString(json['name']);
    final formatted = JsonParsers.asString(json['formatted_name']);
    final price = JsonParsers.asDouble(json['price']);
    final rawDiscounted = json['discounted_price'];
    final discountedPrice = rawDiscounted == null
        ? price
        : JsonParsers.asDouble(rawDiscounted, defaultValue: price);

    return ProductModel(
      id: JsonParsers.asInt(json['id']),
      name: name,
      formattedName: formatted.isNotEmpty ? formatted : name,
      image: JsonParsers.asString(json['image']),
      modifiedImage: JsonParsers.asString(json['modified_image']),
      price: price,
      discountedPrice: discountedPrice,
      discountPercentage: JsonParsers.asDouble(json['discount_percentage']),
      strengthInfo: JsonParsers.asString(json['strength_info']),
      companyInfo: JsonParsers.asString(json['company_info']),
      prescriptionRequired: JsonParsers.asBool(json['prescription_required']),
      isBestSelling: JsonParsers.asBool(json['is_best_selling']),
      isOrderable: JsonParsers.asBool(json['is_orderable'], defaultValue: true),
    );
  }
}

/// Paginated product list wrapper parsed from the top-level `GET products` body.
class PaginatedProducts {
  final List<ProductModel> products;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginatedProducts({
    required this.products,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  factory PaginatedProducts.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(ProductModel.fromJson)
            .toList()
        : <ProductModel>[];

    return PaginatedProducts(
      products: items,
      currentPage: JsonParsers.asInt(json['current_page'], defaultValue: 1),
      lastPage: JsonParsers.asInt(json['last_page'], defaultValue: 1),
      perPage: JsonParsers.asInt(json['per_page'], defaultValue: items.length),
      total: JsonParsers.asInt(json['total'], defaultValue: items.length),
    );
  }
}
