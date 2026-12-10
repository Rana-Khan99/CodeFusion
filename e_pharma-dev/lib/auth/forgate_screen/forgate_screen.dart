import 'package:e_pharma/auth/controllers/auth_controller.dart';
import 'package:e_pharma/core/constants/app_colors.dart';
import 'package:e_pharma/core/constants/app_dimensions.dart';
import 'package:e_pharma/core/spacings/space.dart';
import 'package:e_pharma/core/utils/toast_message.dart';
import 'package:e_pharma/core/widgets/app_button.dart';
import 'package:e_pharma/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ForgateScreen extends StatefulWidget {
  final AuthController? controller;

  const ForgateScreen({super.key, this.controller});

  @override
  State<ForgateScreen> createState() => _ForgateScreenState();
}

class _ForgateScreenState extends State<ForgateScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();

  late final AuthController _authController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _authController = widget.controller ?? AuthController();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    if (_ownsController) {
      _authController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final phone = _phoneController.text.trim();
    final success = await _authController.forgotPassword(phone: phone);

    if (!mounted) return;

    if (success) {
      toastMessage(
        "Verification code sent to $phone",
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
      Navigator.pushNamed(
        context,
        AppRoutes.otpVerifyScreen,
        arguments: {'phone': phone},
      );
    } else {
      final error = _authController.errorMessage ?? "Failed to send OTP. Please try again.";
      toastMessage(
        error,
        AppColors.redColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.textColorPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _authController,
          builder: (context, child) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.PADDING_SIZE_DEFAULT.w,
                vertical: AppDimensions.PADDING_SIZE_LARGE.h,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    verticalSpacing(20),
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        decoration: BoxDecoration(
                          color: AppColors.lightPrimaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_reset_rounded,
                          size: 60.r,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    verticalSpacing(24),
                    Text(
                      "Forgot Password",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 24.sp,
                          ),
                    ),
                    verticalSpacing(8),
                    Text(
                      "Enter your registered phone number to receive a verification OTP code.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textGreyColor,
                        fontSize: 14.sp,
                      ),
                    ),
                    verticalSpacing(36),
                    Text(
                      "Phone Number",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    verticalSpacing(8),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      cursorColor: AppColors.primaryColor,
                      decoration: InputDecoration(
                        hintText: "Enter your phone number",
                        prefixIcon: Icon(
                          Icons.phone_android_rounded,
                          color: AppColors.primaryColor,
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(color: AppColors.greyLight),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(color: AppColors.greyLight),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(
                            color: AppColors.primaryColor,
                            width: 2,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: const BorderSide(color: AppColors.redColor),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter your phone number";
                        }
                        if (value.trim().length < 11) {
                          return "Enter a valid 11-digit phone number";
                        }
                        return null;
                      },
                    ),
                    verticalSpacing(30),
                    _authController.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          )
                        : AppButton(
                            title: "Send OTP",
                            onClick: _handleSendOtp,
                            color: AppColors.primaryColor,
                            borderRadius: 12.r,
                          ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
