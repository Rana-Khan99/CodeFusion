import 'package:cached_network_image/cached_network_image.dart';
import 'package:e_pharma/core/constants/app_asset_paths.dart';
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:e_pharma/feature/home/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Medicine card shared between Best Selling and All/Filtered product grids.
/// All interactive callbacks (`onTap`, `onWishlistTap`, `onAddTap`) remain
/// strictly UI-only per the Home-screen-only scope.
class ProductCard extends StatelessWidget {
  final ProductModel product;
  final double? width;
  final VoidCallback onTap;
  final VoidCallback onWishlistTap;
  final VoidCallback onAddTap;

  const ProductCard({
    super.key,
    required this.product,
    this.width,
    required this.onTap,
    required this.onWishlistTap,
    required this.onAddTap,
  });

  String _formatPrice(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final subtitleParts = [
      if (product.strengthInfo.isNotEmpty) product.strengthInfo,
      if (product.companyInfo.isNotEmpty) product.companyInfo,
    ];
    final subtitle = subtitleParts.join(' • ');

    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: AppColors.whiteColor,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
          side: BorderSide(
            color: AppColors.lightPrimaryColor.withValues(alpha: 0.7),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImageSection(),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 12.5.sp,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColorPrimary,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Montserrat',
                            fontSize: 10.5.sp,
                            color: AppColors.textGreyColor,
                          ),
                        ),
                      ],
                      const Spacer(),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '৳${_formatPrice(product.effectivePrice)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryColor,
                                  ),
                                ),
                                if (product.hasDiscount)
                                  Text(
                                    '৳${_formatPrice(product.price)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 10.5.sp,
                                      color: AppColors.textGreyColor,
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: 6.w),
                          _AddButton(
                            isOrderable: product.isOrderable,
                            onTap: onAddTap,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Ink(
      height: 110.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.greenishWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(15.r)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(10.r),
              child: product.displayImage.isEmpty
                  ? Image.asset(AssetPaths.noImage, fit: BoxFit.contain)
                  : CachedNetworkImage(
                      imageUrl: product.displayImage,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Center(
                        child: Icon(
                          Icons.medication_outlined,
                          size: 28.r,
                          color: AppColors.lightPrimaryColor,
                        ),
                      ),
                      errorWidget: (context, url, error) => Image.asset(
                        AssetPaths.noImage,
                        fit: BoxFit.contain,
                      ),
                    ),
            ),
          ),
          if (product.hasDiscount)
            Positioned(
              top: 8.r,
              left: 8.r,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.redColor,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '-${product.discountPercentage.round()}%',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 6.r,
            right: 6.r,
            child: Material(
              color: AppColors.whiteColor.withValues(alpha: 0.92),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onWishlistTap,
                customBorder: const CircleBorder(),
                child: Padding(
                  padding: EdgeInsets.all(6.r),
                  child: SvgPicture.asset(
                    AssetPaths.favouriteOutlined,
                    width: 15.r,
                    height: 15.r,
                    colorFilter: const ColorFilter.mode(
                      AppColors.textGreyColor,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (product.prescriptionRequired)
            Positioned(
              bottom: 6.r,
              left: 8.r,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: AppColors.ctaLight,
                  borderRadius: BorderRadius.circular(5.r),
                  border: Border.all(
                    color: AppColors.amberColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  'Rx',
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkAmberColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  final bool isOrderable;
  final VoidCallback onTap;

  const _AddButton({
    required this.isOrderable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isOrderable ? AppColors.primaryColor : AppColors.greyLight,
      borderRadius: BorderRadius.circular(9.r),
      child: InkWell(
        onTap: isOrderable ? onTap : null,
        borderRadius: BorderRadius.circular(9.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isOrderable ? Icons.add_rounded : Icons.block_rounded,
                size: 14.r,
                color: AppColors.whiteColor,
              ),
              SizedBox(width: 2.w),
              Text(
                isOrderable ? 'Add' : 'N/A',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 10.5.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.whiteColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
