import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Top bar of the Home screen displaying brand identity and UI-only quick icons.
class HomeHeader extends StatelessWidget {
  final VoidCallback onNotificationTap;
  final VoidCallback onCartTap;

  const HomeHeader({
    super.key,
    required this.onNotificationTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            padding: EdgeInsets.all(6.r),
            decoration: BoxDecoration(
              color: AppColors.CardColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Image.asset(
              'assets/icons/logo.png',
              fit: BoxFit.contain,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'E-Pharma',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textColorPrimary,
                  ),
                ),
                Text(
                  'Your trusted medicine partner',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Montserrat',
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textGreyColor,
                  ),
                ),
              ],
            ),
          ),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            showBadgeDot: true,
            onTap: onNotificationTap,
          ),
          SizedBox(width: 8.w),
          _HeaderIconButton(
            icon: Icons.shopping_cart_outlined,
            tooltip: 'Cart',
            onTap: onCartTap,
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool showBadgeDot;
  final VoidCallback onTap;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    this.showBadgeDot = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.greenishWhite,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 40.r,
            height: 40.r,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 22.r,
                  color: AppColors.textColorPrimary,
                ),
                if (showBadgeDot)
                  Positioned(
                    top: 9.r,
                    right: 9.r,
                    child: Container(
                      width: 7.r,
                      height: 7.r,
                      decoration: const BoxDecoration(
                        color: AppColors.redColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
