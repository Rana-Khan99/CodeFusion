import 'dart:async';
import 'package:dio/dio.dart';
import 'package:e_pharma/core/enums/request_status.dart';
import 'package:e_pharma/feature/home/models/banner_model.dart';
import 'package:e_pharma/feature/home/models/category_model.dart';
import 'package:e_pharma/feature/home/models/product_model.dart';
import 'package:e_pharma/feature/home/repositories/home_repository.dart';
import 'package:flutter/foundation.dart';

/// Manages Home screen state, parallel API loading, inline category/search
/// filtering via `GET /products`, and pagination.
class HomeController extends ChangeNotifier {
  final HomeRepository _repository;
  final Duration searchDebounceDuration;

  HomeController({
    HomeRepository? repository,
    this.searchDebounceDuration = const Duration(milliseconds: 400),
  }) : _repository = repository ?? HomeRepository();

  static const int _bestSellingLimit = 10;
  static const int _productsPerPage = 20;

  bool _isDisposed = false;
  Timer? _searchDebounce;
  CancelToken? _productsCancelToken;
  int _productsRequestSeq = 0;

  // Banners state
  RequestStatus _bannersStatus = RequestStatus.initial;
  String? _bannersError;
  List<BannerModel> _banners = const [];

  // Categories state
  RequestStatus _categoriesStatus = RequestStatus.initial;
  String? _categoriesError;
  List<CategoryModel> _categories = const [];

  // Best selling products state
  RequestStatus _bestSellingStatus = RequestStatus.initial;
  String? _bestSellingError;
  List<ProductModel> _bestSellingProducts = const [];

  // Main / filtered products grid state
  RequestStatus _productsStatus = RequestStatus.initial;
  String? _productsError;
  List<ProductModel> _products = const [];
  int _currentPage = 1;
  bool _hasMoreProducts = false;
  bool _isLoadingMore = false;
  String? _loadMoreError;

  // Active inline filters
  String? _selectedCategorySlug;
  String _searchQuery = '';

  // Getters
  RequestStatus get bannersStatus => _bannersStatus;
  String? get bannersError => _bannersError;
  List<BannerModel> get banners => _banners;

  RequestStatus get categoriesStatus => _categoriesStatus;
  String? get categoriesError => _categoriesError;
  List<CategoryModel> get categories => _categories;

  RequestStatus get bestSellingStatus => _bestSellingStatus;
  String? get bestSellingError => _bestSellingError;
  List<ProductModel> get bestSellingProducts => _bestSellingProducts;

  RequestStatus get productsStatus => _productsStatus;
  String? get productsError => _productsError;
  List<ProductModel> get products => _products;
  int get currentPage => _currentPage;
  bool get hasMoreProducts => _hasMoreProducts;
  bool get isLoadingMore => _isLoadingMore;
  String? get loadMoreError => _loadMoreError;

  String? get selectedCategorySlug => _selectedCategorySlug;
  String get searchQuery => _searchQuery;
  bool get isFiltered =>
      (_selectedCategorySlug != null && _selectedCategorySlug!.isNotEmpty) ||
      _searchQuery.isNotEmpty;

  /// Loads banners, categories, best-selling products, and initial grid
  /// products in parallel.
  Future<void> loadInitialData() async {
    await Future.wait([
      loadBanners(),
      loadCategories(),
      loadBestSellingProducts(),
      _loadFirstProductsPage(),
    ]);
  }

  /// Pull-to-refresh handler that reloads all sections preserving active filters.
  Future<void> refresh() async {
    await Future.wait([
      loadBanners(),
      loadCategories(),
      loadBestSellingProducts(),
      _loadFirstProductsPage(),
    ]);
  }

  Future<void> loadBanners() async {
    _bannersStatus = RequestStatus.loading;
    _bannersError = null;
    _safeNotify();

    final response = await _repository.fetchBanners();
    if (_isDisposed) return;

    if (response.success && response.data != null) {
      _banners = response.data!;
      _bannersStatus = RequestStatus.success;
    } else {
      _bannersError = response.message;
      _bannersStatus = RequestStatus.failure;
    }
    _safeNotify();
  }

  Future<void> loadCategories() async {
    _categoriesStatus = RequestStatus.loading;
    _categoriesError = null;
    _safeNotify();

    final response = await _repository.fetchCategories();
    if (_isDisposed) return;

    if (response.success && response.data != null) {
      _categories = response.data!;
      _categoriesStatus = RequestStatus.success;
    } else {
      _categoriesError = response.message;
      _categoriesStatus = RequestStatus.failure;
    }
    _safeNotify();
  }

  Future<void> loadBestSellingProducts() async {
    _bestSellingStatus = RequestStatus.loading;
    _bestSellingError = null;
    _safeNotify();

    final response = await _repository.fetchProducts(
      page: 1,
      perPage: _bestSellingLimit,
      bestSelling: true,
    );
    if (_isDisposed) return;

    if (response.success && response.data != null) {
      _bestSellingProducts = response.data!.products;
      _bestSellingStatus = RequestStatus.success;
    } else {
      _bestSellingError = response.message;
      _bestSellingStatus = RequestStatus.failure;
    }
    _safeNotify();
  }

  /// Toggles the active category filter (`null` clears the filter).
  /// Tapping the already-selected category clears it back to all products.
  Future<void> selectCategory(String? slug) async {
    final normalized = slug?.trim();
    final nextSlug = (normalized == null || normalized.isEmpty || normalized == _selectedCategorySlug)
        ? null
        : normalized;

    if (nextSlug == _selectedCategorySlug) return;
    _selectedCategorySlug = nextSlug;
    await _loadFirstProductsPage();
  }

  /// Debounced inline product search using `GET products?name=...`.
  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(searchDebounceDuration, () {
      searchProducts(query);
    });
  }

  /// Immediately executes an inline product search using `GET products?name=...`.
  Future<void> searchProducts(String query) async {
    _searchDebounce?.cancel();
    final normalized = query.trim();
    if (normalized == _searchQuery && _productsStatus != RequestStatus.failure) {
      return;
    }
    _searchQuery = normalized;
    await _loadFirstProductsPage();
  }

  /// Clears both active category and search query filters.
  Future<void> clearFilters() async {
    _searchDebounce?.cancel();
    if (!isFiltered) return;
    _selectedCategorySlug = null;
    _searchQuery = '';
    await _loadFirstProductsPage();
  }

  /// Retries loading the current product grid page 1.
  Future<void> retryProducts() => _loadFirstProductsPage();

  /// Loads the next page of products when pagination is available.
  Future<void> loadMoreProducts() async {
    if (_isLoadingMore ||
        !_hasMoreProducts ||
        _productsStatus == RequestStatus.loading) {
      return;
    }

    final int requestSeq = _productsRequestSeq;
    final int nextPage = _currentPage + 1;
    _isLoadingMore = true;
    _loadMoreError = null;
    _safeNotify();

    final response = await _repository.fetchProducts(
      page: nextPage,
      perPage: _productsPerPage,
      categorySlug: _selectedCategorySlug,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
    );

    if (_isDisposed || requestSeq != _productsRequestSeq) return;

    _isLoadingMore = false;
    if (response.success && response.data != null) {
      final pageData = response.data!;
      _products = [..._products, ...pageData.products];
      _currentPage = pageData.currentPage;
      _hasMoreProducts = pageData.hasMore;
    } else {
      _loadMoreError = response.message;
    }
    _safeNotify();
  }

  Future<void> _loadFirstProductsPage() async {
    _productsCancelToken?.cancel('Superseded by newer products request');
    final cancelToken = CancelToken();
    _productsCancelToken = cancelToken;
    final int requestSeq = ++_productsRequestSeq;

    _productsStatus = RequestStatus.loading;
    _productsError = null;
    _isLoadingMore = false;
    _loadMoreError = null;
    _currentPage = 1;
    _hasMoreProducts = false;
    _safeNotify();

    final response = await _repository.fetchProducts(
      page: 1,
      perPage: _productsPerPage,
      categorySlug: _selectedCategorySlug,
      searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
      cancelToken: cancelToken,
    );

    if (_isDisposed ||
        cancelToken.isCancelled ||
        requestSeq != _productsRequestSeq) {
      return;
    }

    if (response.success && response.data != null) {
      final pageData = response.data!;
      _products = pageData.products;
      _currentPage = pageData.currentPage;
      _hasMoreProducts = pageData.hasMore;
      _productsStatus = RequestStatus.success;
    } else {
      _productsError = response.message;
      _productsStatus = RequestStatus.failure;
    }
    _safeNotify();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _searchDebounce?.cancel();
    _productsCancelToken?.cancel('HomeController disposed');
    super.dispose();
  }
}
