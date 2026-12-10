import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Rounded search input that filters Home products inline via `GET /products`.
class HomeSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const HomeSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          return Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColors.greenishWhite,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: AppColors.lightPrimaryColor,
                width: 1,
              ),
            ),
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 13.sp,
                color: AppColors.textColorPrimary,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                hintText: 'Search medicines, generics...',
                hintStyle: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 13.sp,
                  color: AppColors.textGreyColor,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.primaryColor,
                  size: 22.r,
                ),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: onClear,
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textGreyColor,
                          size: 20.r,
                        ),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
