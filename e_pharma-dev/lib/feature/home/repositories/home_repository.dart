import 'package:dio/dio.dart';
import 'package:e_pharma/core/configs/api_endpoints.dart';
import 'package:e_pharma/core/services/network/api_response.dart';
import 'package:e_pharma/core/services/network/api_service.dart';
import 'package:e_pharma/feature/home/models/banner_model.dart';
import 'package:e_pharma/feature/home/models/category_model.dart';
import 'package:e_pharma/feature/home/models/product_model.dart';

/// Fetches Home screen data (banners, categories, and paginated/filtered
/// products) using [ApiService].
class HomeRepository {
  final ApiService _apiService;

  HomeRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Fetches promotional banners for [pageKey] (defaults to `'home'`).
  Future<ApiResponse<List<BannerModel>>> fetchBanners({
    String pageKey = 'home',
  }) async {
    final response = await _apiService.get(
      ApiEndpoints.bannersList,
      queryParameters: {'page_key': pageKey},
    );

    return _parseListResponse<BannerModel>(
      response,
      (json) => BannerModel.fromJson(json),
      filter: (banner) => banner.imagePath.isNotEmpty,
      emptyFormatError: 'Unexpected banners response format.',
    );
  }

  /// Fetches product categories from `GET categories`.
  Future<ApiResponse<List<CategoryModel>>> fetchCategories({
    bool? featured,
  }) async {
    final queryParameters = featured == null
        ? null
        : <String, dynamic>{'featured': featured ? 1 : 0};

    final response = await _apiService.get(
      ApiEndpoints.getCategory,
      queryParameters: queryParameters,
    );

    return _parseListResponse<CategoryModel>(
      response,
      (json) => CategoryModel.fromJson(json),
      emptyFormatError: 'Unexpected categories response format.',
    );
  }

  /// Fetches paginated/filtered products from `GET products`.
  ///
  /// Uses `products?name=...` instead of `product/search` because the latter
  /// times out on the backend while `/products` supports all Home filters.
  Future<ApiResponse<PaginatedProducts>> fetchProducts({
    int page = 1,
    int perPage = 20,
    bool? bestSelling,
    bool? featured,
    String? categorySlug,
    String? searchQuery,
    CancelToken? cancelToken,
  }) async {
    final queryParameters = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (bestSelling == true) 'best-selling': 1,
      if (featured == true) 'featured': 1,
      if (categorySlug != null && categorySlug.trim().isNotEmpty)
        'category': categorySlug.trim(),
      if (searchQuery != null && searchQuery.trim().isNotEmpty)
        'name': searchQuery.trim(),
    };

    final response = await _apiService.get(
      ApiEndpoints.productList,
      queryParameters: queryParameters,
      cancelToken: cancelToken,
    );

    if (!response.success) {
      return ApiResponse.error(response.message);
    }

    final body = response.data;
    if (body is Map<String, dynamic>) {
      return ApiResponse.success(
        PaginatedProducts.fromJson(body),
        message: response.message,
      );
    }

    return ApiResponse.error('Unexpected products response format.');
  }

  ApiResponse<List<T>> _parseListResponse<T>(
    ApiResponse<dynamic> response,
    T Function(Map<String, dynamic> json) fromJson, {
    bool Function(T item)? filter,
    required String emptyFormatError,
  }) {
    if (!response.success) {
      return ApiResponse.error(response.message);
    }

    final body = response.data;
    if (body is! Map<String, dynamic>) {
      return ApiResponse.error(emptyFormatError);
    }

    final rawList = body['data'];
    if (rawList == null) {
      return ApiResponse.success(<T>[], message: response.message);
    }
    if (rawList is! List) {
      return ApiResponse.error(emptyFormatError);
    }

    final parsed = rawList
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .where((item) => filter == null || filter(item))
        .toList();

    return ApiResponse.success(parsed, message: response.message);
  }
}
