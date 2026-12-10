import 'package:e_pharma/core/constants/app_asset_paths.dart';
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Persistent 4-tab bottom navigation bar (`Home`, `Wishlist`, `Cart`, `Profile`)
/// attached directly to [HomeScreen].
class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const HomeBottomNavBar({
    super.key,
    this.currentIndex = 0,
    required this.onTap,
  });

  static const List<_BottomNavItemData> _items = [
    _BottomNavItemData(
      label: 'Home',
      svgAsset: AssetPaths.home,
    ),
    _BottomNavItemData(
      label: 'Wishlist',
      svgAsset: AssetPaths.favouriteOutlined,
    ),
    _BottomNavItemData(
      label: 'Cart',
      icon: Icons.shopping_cart_outlined,
    ),
    _BottomNavItemData(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(
          top: BorderSide(
            color: AppColors.greyLight.withValues(alpha: 0.35),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = index == currentIndex;
              final activeColor =
                  isSelected ? AppColors.primaryColor : AppColors.textGreyColor;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  splashColor: AppColors.lightPrimaryColor.withValues(alpha: 0.4),
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                          horizontal: 14.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.selectedTabColor
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: _NavIcon(item: item, color: activeColor),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Montserrat',
                          fontSize: 11.sp,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: activeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  final _BottomNavItemData item;
  final Color color;

  const _NavIcon({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    if (item.svgAsset != null) {
      return SvgPicture.asset(
        item.svgAsset!,
        width: 20.r,
        height: 20.r,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    return Icon(
      item.icon,
      size: 22.r,
      color: color,
    );
  }
}

class _BottomNavItemData {
  final String label;
  final String? svgAsset;
  final IconData? icon;

  const _BottomNavItemData({
    required this.label,
    this.svgAsset,
    this.icon,
  });
}
