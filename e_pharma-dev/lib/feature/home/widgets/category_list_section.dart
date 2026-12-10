import 'package:cached_network_image/cached_network_image.dart';
import 'package:e_pharma/core/constants/app_asset_paths.dart';
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:e_pharma/core/enums/request_status.dart';
import 'package:e_pharma/feature/home/models/category_model.dart';
import 'package:e_pharma/feature/home/widgets/home_shimmer_loading.dart';
import 'package:e_pharma/feature/home/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Horizontal categories list supporting SVG and raster icons and inline
/// category filtering via `GET /products?category=<slug>`.
class CategoryListSection extends StatelessWidget {
  final RequestStatus status;
  final List<CategoryModel> categories;
  final String? selectedSlug;
  final String? errorMessage;
  final ValueChanged<String?> onSelectCategory;
  final VoidCallback onRetry;
  final VoidCallback onSeeAllTap;

  const CategoryListSection({
    super.key,
    required this.status,
    required this.categories,
    required this.selectedSlug,
    required this.errorMessage,
    required this.onSelectCategory,
    required this.onRetry,
    required this.onSeeAllTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Categories',
          actionLabel: 'See All',
          onActionTap: onSeeAllTap,
        ),
        SizedBox(height: 12.h),
        _buildBody(),
      ],
    );
  }

  Widget _buildBody() {
    if (status == RequestStatus.loading || status == RequestStatus.initial) {
      return const CategoriesLoadingPlaceholder();
    }

    if (status == RequestStatus.failure) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SectionErrorCard(
          message: errorMessage ?? 'Failed to load categories.',
          onRetry: onRetry,
        ),
      );
    }

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(categories.length + 1, (index) {
          final Widget tile;
          if (index == 0) {
            final isAllSelected =
                selectedSlug == null || selectedSlug!.isEmpty;
            tile = _CategoryTile(
              label: 'All',
              isSelected: isAllSelected,
              onTap: () => onSelectCategory(null),
              iconBuilder: (_) => Icon(
                Icons.grid_view_rounded,
                size: 24.r,
                color: isAllSelected
                    ? AppColors.primaryColor
                    : AppColors.textColorSecondary,
              ),
            );
          } else {
            final category = categories[index - 1];
            final isSelected = category.slug == selectedSlug;
            tile = _CategoryTile(
              label: category.displayName,
              isSelected: isSelected,
              onTap: () => onSelectCategory(category.slug),
              iconBuilder: (_) => _CategoryThumbnail(category: category),
            );
          }

          return Padding(
            padding: EdgeInsets.only(
              right: index == categories.length ? 0 : 12.w,
            ),
            child: tile,
          );
        }),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final WidgetBuilder iconBuilder;

  const _CategoryTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.iconBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 72.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 58.r,
              height: 58.r,
              padding: EdgeInsets.all(11.r),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.selectedTabColor
                    : AppColors.greenishWhite,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryColor
                      : AppColors.lightPrimaryColor.withValues(alpha: 0.65),
                  width: isSelected ? 1.6 : 1,
                ),
              ),
              child: Center(child: Builder(builder: iconBuilder)),
            ),
            SizedBox(height: 6.h),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 10.5.sp,
                height: 1.15,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.primaryColor
                    : AppColors.textColorPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryThumbnail extends StatelessWidget {
  final CategoryModel category;

  const _CategoryThumbnail({required this.category});

  @override
  Widget build(BuildContext context) {
    if (category.image.isEmpty) {
      return Image.asset(AssetPaths.noImage, fit: BoxFit.contain);
    }

    if (category.isSvg) {
      return SvgPicture.network(
        category.image,
        width: 30.r,
        height: 30.r,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => Icon(
          Icons.medication_outlined,
          size: 22.r,
          color: AppColors.secondaryColor,
        ),
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.medication_outlined,
          size: 22.r,
          color: AppColors.secondaryColor,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: category.image,
      width: 30.r,
      height: 30.r,
      fit: BoxFit.contain,
      placeholder: (context, url) => Icon(
        Icons.medication_outlined,
        size: 22.r,
        color: AppColors.secondaryColor,
      ),
      errorWidget: (context, url, error) => Image.asset(
        AssetPaths.noImage,
        fit: BoxFit.contain,
      ),
    );
  }
}
