import 'dart:math' as math;
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Soft-tinted rounded placeholder block used during section loading states.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.CardColor,
        borderRadius: BorderRadius.circular(borderRadius.r),
      ),
    );
  }
}

/// Reusable inline error card with a retry trigger for Home sections.
class SectionErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const SectionErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.greenishWhite,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.redColor.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: AppColors.redColor,
            size: 22.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 12.sp,
                color: AppColors.textColorSecondary,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Retry',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BannerLoadingPlaceholder extends StatelessWidget {
  const BannerLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: SkeletonBox(
        width: double.infinity,
        height: 150.h,
        borderRadius: 16,
      ),
    );
  }
}

class CategoriesLoadingPlaceholder extends StatelessWidget {
  const CategoriesLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: List.generate(
          5,
          (index) => Padding(
            padding: EdgeInsets.only(right: index == 4 ? 0 : 14.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(width: 56.r, height: 56.r, borderRadius: 28),
                SizedBox(height: 8.h),
                SkeletonBox(width: 52.w, height: 11.h, borderRadius: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductsRowLoadingPlaceholder extends StatelessWidget {
  const ProductsRowLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final cardHeight = math.max(244.h, 234.0);
    return SizedBox(
      height: cardHeight,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        separatorBuilder: (context, index) => SizedBox(width: 12.w),
        itemBuilder: (context, index) => SkeletonBox(
          width: 160.w,
          height: cardHeight,
          borderRadius: 16,
        ),
      ),
    );
  }
}

class ProductsGridLoadingPlaceholder extends StatelessWidget {
  const ProductsGridLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final cardHeight = math.max(244.h, 234.0);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
          mainAxisExtent: cardHeight,
        ),
        itemBuilder: (context, index) => SkeletonBox(
          height: cardHeight,
          borderRadius: 16,
        ),
      ),
    );
  }
}
