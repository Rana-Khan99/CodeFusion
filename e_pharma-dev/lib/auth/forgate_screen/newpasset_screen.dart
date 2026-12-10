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

class NewpassetScreen extends StatefulWidget {
  final AuthController? controller;

  const NewpassetScreen({super.key, this.controller});

  @override
  State<NewpassetScreen> createState() => _NewpassetScreenState();
}

class _NewpassetScreenState extends State<NewpassetScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  late final AuthController _authController;
  late final bool _ownsController;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  String _phone = '';
  String _otp = '';
  bool _isProfileUpdate = false;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _authController = widget.controller ?? AuthController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null) {
      _phone = args['phone']?.toString() ?? '';
      _otp = args['otp']?.toString() ?? '';
      _isProfileUpdate = args['is_profile_update'] as bool? ?? false;
    }
  }

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    if (_ownsController) {
      _authController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final newPass = _newPasswordController.text.trim();
    final confirmPass = _confirmPasswordController.text.trim();
    bool success = false;

    if (_isProfileUpdate) {
      success = await _authController.updatePassword(
        oldPassword: _oldPasswordController.text.trim(),
        newPassword: newPass,
        confirmPassword: confirmPass,
      );
    } else {
      success = await _authController.resetPassword(
        phone: _phone,
        otp: _otp,
        newPassword: newPass,
      );
    }

    if (!mounted) return;

    if (success) {
      toastMessage(
        "Password changed successfully! Please login.",
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.loginScreen,
        (route) => false,
      );
    } else {
      final error = _authController.errorMessage ?? "Failed to reset password. Please try again.";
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
                    verticalSpacing(10),
                    Center(
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        decoration: BoxDecoration(
                          color: AppColors.lightPrimaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.vpn_key_rounded,
                          size: 60.r,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    verticalSpacing(20),
                    Text(
                      _isProfileUpdate ? "Change Password" : "Reset Password",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 24.sp,
                          ),
                    ),
                    verticalSpacing(8),
                    Text(
                      _isProfileUpdate
                          ? "Enter your old password and new password to update."
                          : "Create a new secure password for your account.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textGreyColor,
                        fontSize: 14.sp,
                      ),
                    ),
                    verticalSpacing(30),

                    if (_isProfileUpdate) ...[
                      Text(
                        "Old Password",
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textColorPrimary,
                        ),
                      ),
                      verticalSpacing(8),
                      TextFormField(
                        controller: _oldPasswordController,
                        obscureText: _obscureOld,
                        cursorColor: AppColors.primaryColor,
                        decoration: InputDecoration(
                          hintText: "Enter old password",
                          prefixIcon: Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.primaryColor,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureOld
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.greyColor,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureOld = !_obscureOld;
                              });
                            },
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
                            return "Please enter your old password";
                          }
                          return null;
                        },
                      ),
                      verticalSpacing(16),
                    ],

                    Text(
                      "New Password",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    verticalSpacing(8),
                    TextFormField(
                      controller: _newPasswordController,
                      obscureText: _obscureNew,
                      cursorColor: AppColors.primaryColor,
                      decoration: InputDecoration(
                        hintText: "Enter new password (min 6 chars)",
                        prefixIcon: Icon(
                          Icons.lock_clock_outlined,
                          color: AppColors.primaryColor,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureNew
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.greyColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureNew = !_obscureNew;
                            });
                          },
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
                          return "Please enter a new password";
                        }
                        if (value.trim().length < 6) {
                          return "Password must be at least 6 characters";
                        }
                        return null;
                      },
                    ),

                    verticalSpacing(16),

                    Text(
                      "Confirm New Password",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    verticalSpacing(8),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      cursorColor: AppColors.primaryColor,
                      decoration: InputDecoration(
                        hintText: "Confirm new password",
                        prefixIcon: Icon(
                          Icons.lock_reset_rounded,
                          color: AppColors.primaryColor,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.greyColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirm = !_obscureConfirm;
                            });
                          },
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
                          return "Please confirm your new password";
                        }
                        if (value.trim() != _newPasswordController.text.trim()) {
                          return "Passwords do not match";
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
                            title: "Submit",
                            onClick: _handleResetPassword,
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
