import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:e_pharma/core/constants/app_asset_paths.dart';
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:e_pharma/core/enums/request_status.dart';
import 'package:e_pharma/feature/home/models/banner_model.dart';
import 'package:e_pharma/feature/home/widgets/home_shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Promotional banner carousel backed by `GET banners/list?page_key=home`.
class HomeBannerSlider extends StatefulWidget {
  final RequestStatus status;
  final List<BannerModel> banners;
  final String? errorMessage;
  final VoidCallback onRetry;
  final ValueChanged<BannerModel>? onBannerTap;

  const HomeBannerSlider({
    super.key,
    required this.status,
    required this.banners,
    required this.errorMessage,
    required this.onRetry,
    this.onBannerTap,
  });

  @override
  State<HomeBannerSlider> createState() => _HomeBannerSliderState();
}

class _HomeBannerSliderState extends State<HomeBannerSlider> {
  int _activeIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.status == RequestStatus.loading ||
        widget.status == RequestStatus.initial) {
      return const BannerLoadingPlaceholder();
    }

    if (widget.status == RequestStatus.failure) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SectionErrorCard(
          message: widget.errorMessage ?? 'Failed to load banners.',
          onRetry: widget.onRetry,
        ),
      );
    }

    if (widget.banners.isEmpty) {
      return const _DefaultPromoBanner();
    }

    final safeIndex = _activeIndex >= widget.banners.length ? 0 : _activeIndex;

    return Column(
      children: [
        CarouselSlider.builder(
          itemCount: widget.banners.length,
          options: CarouselOptions(
            height: 152.h,
            viewportFraction: 1.0,
            autoPlay: widget.banners.length > 1,
            autoPlayInterval: const Duration(seconds: 4),
            enlargeCenterPage: false,
            onPageChanged: (index, _) {
              setState(() => _activeIndex = index);
            },
          ),
          itemBuilder: (context, index, _) {
            final banner = widget.banners[index];
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Material(
                  color: AppColors.CardColor,
                  child: InkWell(
                    onTap: () => widget.onBannerTap?.call(banner),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: banner.imagePath,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => const SkeletonBox(
                            height: double.infinity,
                            borderRadius: 16,
                          ),
                          errorWidget: (context, url, error) => Image.asset(
                            AssetPaths.Placeholder,
                            fit: BoxFit.cover,
                          ),
                        ),
                        if (banner.title.isNotEmpty)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 10.h,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    AppColors.blackColor.withValues(alpha: 0.65),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                              child: Text(
                                banner.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        if (widget.banners.length > 1) ...[
          SizedBox(height: 10.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.banners.length, (index) {
              final isActive = index == safeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: EdgeInsets.symmetric(horizontal: 3.w),
                width: isActive ? 20.w : 7.w,
                height: 7.h,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryColor
                      : AppColors.greyLight.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4.r),
                ),
              );
            }),
          ),
        ],
      ],
    );
  }
}

class _DefaultPromoBanner extends StatelessWidget {
  const _DefaultPromoBanner();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        constraints: BoxConstraints(minHeight: 132.h),
        width: double.infinity,
        padding: EdgeInsets.all(18.r),
        decoration: BoxDecoration(
          gradient: AppColors.appBGGradientColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Fast & Genuine Medicine',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.whiteColor,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Order authentic healthcare products right to your door.',
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 12.sp,
                color: AppColors.whiteColor.withValues(alpha: 0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
