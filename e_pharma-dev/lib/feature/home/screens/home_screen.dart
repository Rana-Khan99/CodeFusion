import 'dart:math' as math;
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:e_pharma/core/enums/request_status.dart';
import 'package:e_pharma/feature/home/controllers/home_controller.dart';
import 'package:e_pharma/feature/home/models/banner_model.dart';
import 'package:e_pharma/feature/home/models/product_model.dart';
import 'package:e_pharma/feature/home/widgets/category_list_section.dart';
import 'package:e_pharma/feature/home/widgets/home_banner_slider.dart';
import 'package:e_pharma/feature/home/widgets/home_bottom_nav_bar.dart';
import 'package:e_pharma/feature/home/widgets/home_header.dart';
import 'package:e_pharma/feature/home/widgets/home_search_bar.dart';
import 'package:e_pharma/feature/home/widgets/home_shimmer_loading.dart';
import 'package:e_pharma/feature/home/widgets/prescription_banner.dart';
import 'package:e_pharma/feature/home/widgets/product_card.dart';
import 'package:e_pharma/feature/home/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// E-Pharma Home screen connected to [HomeController] with an attached
/// 4-tab [HomeBottomNavBar] and strictly UI-only cross-screen button stubs.
class HomeScreen extends StatefulWidget {
  final HomeController? controller;

  const HomeScreen({super.key, this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeController _controller;
  late final bool _ownsController;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HomeController();
    _controller.loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 250) {
      _controller.loadMoreProducts();
    }
  }

  void _onBottomNavTap(int index) {
    if (index == 0) return;
    // TODO: Wire navigation to Wishlist (1), Cart (2), and Profile (3) when teammate screens are ready.
  }

  void _onNotificationTap() {
    // TODO: Navigate to Notifications screen when ready.
  }

  void _onCartTap() {
    // TODO: Navigate to Cart screen when ready.
  }

  void _onBannerTap(BannerModel banner) {
    // TODO: Handle banner deep-link / promotion screen when ready.
  }

  void _onUploadPrescriptionTap() {
    // TODO: Navigate to Prescription Upload screen when ready.
  }

  void _onSeeAllCategoriesTap() {
    // TODO: Navigate to All Categories screen when ready.
  }

  void _onSeeAllProductsTap() {
    // TODO: Navigate to All Products / Best Selling screen when ready.
  }

  void _onProductTap(ProductModel product) {
    // TODO: Navigate to Product Details screen when ready.
  }

  void _onWishlistTap(ProductModel product) {
    // TODO: Toggle wishlist item via API when Wishlist/Auth module is connected.
  }

  void _onAddToCartTap(ProductModel product) {
    // TODO: Add product to cart via API when Cart/Auth module is connected.
  }

  void _handleClearSearch() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _controller.searchProducts('');
  }

  void _handleResetAllFilters() {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    _controller.clearFilters();
  }

  String _resolveGridTitle() {
    if (_controller.searchQuery.isNotEmpty) {
      return 'Results for "${_controller.searchQuery}"';
    }
    final slug = _controller.selectedCategorySlug;
    if (slug != null && slug.isNotEmpty) {
      for (final category in _controller.categories) {
        if (category.slug == slug) return category.name;
      }
      return 'Filtered Medicines';
    }
    return 'All Medicines';
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: HomeBottomNavBar(
        currentIndex: 0,
        onTap: _onBottomNavTap,
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return RefreshIndicator(
              color: AppColors.primaryColor,
              onRefresh: _controller.refresh,
              child: CustomScrollView(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: HomeHeader(
                      onNotificationTap: _onNotificationTap,
                      onCartTap: _onCartTap,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 8.h)),
                  SliverToBoxAdapter(
                    child: HomeSearchBar(
                      controller: _searchController,
                      onChanged: _controller.onSearchChanged,
                      onSubmitted: _controller.searchProducts,
                      onClear: _handleClearSearch,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                  if (!_controller.isFiltered) ...[
                    SliverToBoxAdapter(
                      child: HomeBannerSlider(
                        status: _controller.bannersStatus,
                        banners: _controller.banners,
                        errorMessage: _controller.bannersError,
                        onRetry: _controller.loadBanners,
                        onBannerTap: _onBannerTap,
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 16.h)),
                    SliverToBoxAdapter(
                      child: PrescriptionBanner(
                        onUploadTap: _onUploadPrescriptionTap,
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  ],
                  SliverToBoxAdapter(
                    child: CategoryListSection(
                      status: _controller.categoriesStatus,
                      categories: _controller.categories,
                      selectedSlug: _controller.selectedCategorySlug,
                      errorMessage: _controller.categoriesError,
                      onSelectCategory: _controller.selectCategory,
                      onRetry: _controller.loadCategories,
                      onSeeAllTap: _onSeeAllCategoriesTap,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                  if (!_controller.isFiltered) ...[
                    SliverToBoxAdapter(
                      child: SectionHeader(
                        title: 'Best Selling',
                        actionLabel: 'See All',
                        onActionTap: _onSeeAllProductsTap,
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: 12.h)),
                    SliverToBoxAdapter(child: _buildBestSellingSection()),
                    SliverToBoxAdapter(child: SizedBox(height: 22.h)),
                  ],
                  SliverToBoxAdapter(
                    child: SectionHeader(
                      title: _resolveGridTitle(),
                      actionLabel: _controller.isFiltered ? 'Clear' : 'See All',
                      onActionTap: _controller.isFiltered
                          ? _handleResetAllFilters
                          : _onSeeAllProductsTap,
                    ),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 12.h)),
                  ..._buildProductsGridSlivers(),
                  SliverToBoxAdapter(child: SizedBox(height: 24.h)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBestSellingSection() {
    final status = _controller.bestSellingStatus;

    if (status == RequestStatus.loading || status == RequestStatus.initial) {
      return const ProductsRowLoadingPlaceholder();
    }

    if (status == RequestStatus.failure) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SectionErrorCard(
          message:
              _controller.bestSellingError ?? 'Failed to load best sellers.',
          onRetry: _controller.loadBestSellingProducts,
        ),
      );
    }

    final items = _controller.bestSellingProducts;
    if (items.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Text(
          'No best selling medicines right now.',
          style: TextStyle(
            fontFamily: 'Montserrat',
            fontSize: 12.sp,
            color: AppColors.textGreyColor,
          ),
        ),
      );
    }

    final cardHeight = math.max(248.h, 238.0);
    return SizedBox(
      height: cardHeight,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (_, index) => _buildProductCard(
          items[index],
          width: 164.w,
        ),
      ),
    );
  }

  List<Widget> _buildProductsGridSlivers() {
    final status = _controller.productsStatus;

    if (status == RequestStatus.loading || status == RequestStatus.initial) {
      return const [
        SliverToBoxAdapter(child: ProductsGridLoadingPlaceholder()),
      ];
    }

    if (status == RequestStatus.failure) {
      return [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: SectionErrorCard(
              message: _controller.productsError ?? 'Failed to load medicines.',
              onRetry: _controller.retryProducts,
            ),
          ),
        ),
      ];
    }

    final items = _controller.products;
    if (items.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: _EmptyProductsCard(
            isFiltered: _controller.isFiltered,
            onReset: _handleResetAllFilters,
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (_, index) => _buildProductCard(items[index]),
            childCount: items.length,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            mainAxisExtent: math.max(248.h, 238.0),
          ),
        ),
      ),
      SliverToBoxAdapter(child: _buildPaginationFooter()),
    ];
  }

  Widget _buildPaginationFooter() {
    if (_controller.isLoadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryColor,
          ),
        ),
      );
    }

    if (_controller.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 0),
        child: SectionErrorCard(
          message: _controller.loadMoreError!,
          onRetry: _controller.loadMoreProducts,
        ),
      );
    }

    if (_controller.hasMoreProducts) {
      return Padding(
        padding: EdgeInsets.only(top: 14.h),
        child: Center(
          child: OutlinedButton(
            onPressed: _controller.loadMoreProducts,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              side: const BorderSide(color: AppColors.primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            ),
            child: Text(
              'Load More',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildProductCard(ProductModel product, {double? width}) {
    return ProductCard(
      product: product,
      width: width,
      onTap: () => _onProductTap(product),
      onWishlistTap: () => _onWishlistTap(product),
      onAddTap: () => _onAddToCartTap(product),
    );
  }
}

class _EmptyProductsCard extends StatelessWidget {
  final bool isFiltered;
  final VoidCallback onReset;

  const _EmptyProductsCard({
    required this.isFiltered,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 28.h),
        decoration: BoxDecoration(
          color: AppColors.greenishWhite,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          children: [
            Icon(
              Icons.medication_liquid_outlined,
              size: 40.r,
              color: AppColors.secondaryColor,
            ),
            SizedBox(height: 10.h),
            Text(
              'No medicines found',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textColorPrimary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              isFiltered
                  ? 'Try another medicine name or clear your filters.'
                  : 'Pull down to refresh the catalog.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 12.sp,
                color: AppColors.textGreyColor,
              ),
            ),
            if (isFiltered) ...[
              SizedBox(height: 12.h),
              ElevatedButton(
                onPressed: onReset,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.whiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                child: Text(
                  'Reset Filters',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
