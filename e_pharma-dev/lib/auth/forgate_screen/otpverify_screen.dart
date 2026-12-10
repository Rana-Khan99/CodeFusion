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

class OtpVerifyScreen extends StatefulWidget {
  final AuthController? controller;

  const OtpVerifyScreen({super.key, this.controller});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _otpController = TextEditingController();

  late final AuthController _authController;
  late final bool _ownsController;
  String _phone = '';
  String? _userId;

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
      _userId = args['id']?.toString();
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    if (_ownsController) {
      _authController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleVerifyOtp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final otp = _otpController.text.trim();
    final success = await _authController.verifyOtp(
      id: _userId,
      phone: _phone,
      otp: otp,
    );

    if (!mounted) return;

    if (success) {
      toastMessage(
        "OTP verified successfully!",
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
      Navigator.pushNamed(
        context,
        AppRoutes.newPasswordScreen,
        arguments: {
          'phone': _phone,
          'otp': otp,
        },
      );
    } else {
      final error = _authController.errorMessage ?? "Invalid OTP code. Please try again.";
      toastMessage(
        error,
        AppColors.redColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
    }
  }

  Future<void> _handleResendOtp() async {
    if (_phone.isEmpty) return;
    final success = await _authController.forgotPassword(phone: _phone);
    if (!mounted) return;
    if (success) {
      toastMessage(
        "OTP resent to $_phone",
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
    } else {
      toastMessage(
        _authController.errorMessage ?? "Failed to resend OTP.",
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
                          Icons.mark_email_read_rounded,
                          size: 60.r,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                    verticalSpacing(24),
                    Text(
                      "Verify OTP Code",
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 24.sp,
                          ),
                    ),
                    verticalSpacing(8),
                    Text(
                      "Enter the OTP code sent to ${_phone.isNotEmpty ? _phone : 'your phone'}",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textGreyColor,
                        fontSize: 14.sp,
                      ),
                    ),
                    verticalSpacing(36),
                    Text(
                      "OTP Code",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    verticalSpacing(8),
                    TextFormField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 6,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8,
                        color: AppColors.primaryColor,
                      ),
                      cursorColor: AppColors.primaryColor,
                      decoration: InputDecoration(
                        hintText: "••••••",
                        hintStyle: TextStyle(
                          fontSize: 22.sp,
                          letterSpacing: 8,
                          color: AppColors.greyColor,
                        ),
                        counterText: "",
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
                          return "Please enter OTP code";
                        }
                        if (value.trim().length < 4) {
                          return "Enter a valid OTP code";
                        }
                        return null;
                      },
                    ),
                    verticalSpacing(24),
                    _authController.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          )
                        : AppButton(
                            title: "Verify Code",
                            onClick: _handleVerifyOtp,
                            color: AppColors.primaryColor,
                            borderRadius: 12.r,
                          ),
                    verticalSpacing(20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Didn't receive code? ",
                          style: TextStyle(
                            color: AppColors.textColorSecondary,
                            fontSize: 14.sp,
                          ),
                        ),
                        GestureDetector(
                          onTap: _handleResendOtp,
                          child: Text(
                            "Resend OTP",
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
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
