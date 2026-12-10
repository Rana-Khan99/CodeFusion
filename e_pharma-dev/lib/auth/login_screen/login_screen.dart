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

class LoginScreen extends StatefulWidget {
  final AuthController? controller;

  const LoginScreen({super.key, this.controller});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late final AuthController _authController;
  late final bool _ownsController;
  bool _obscurePassword = true;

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
    if (args != null && args.containsKey('phone') && _phoneController.text.isEmpty) {
      _phoneController.text = args['phone']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    if (_ownsController) {
      _authController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final success = await _authController.login(
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      toastMessage(
        "Login Successful!",
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.homeScreen,
        (route) => false,
      );
    } else {
      final error = _authController.errorMessage ?? "Login failed. Please check credentials.";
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
                    verticalSpacing(30),
                    // Logo and Title Header
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: EdgeInsets.all(16.r),
                            decoration: BoxDecoration(
                              color: AppColors.lightPrimaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: Image.asset(
                              "assets/icons/logo.png",
                              width: 80.w,
                              height: 80.h,
                              errorBuilder: (context, error, stackTrace) => Icon(
                                Icons.local_pharmacy_rounded,
                                size: 60.r,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                          verticalSpacing(20),
                          Text(
                            "Welcome Back",
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 26.sp,
                                ),
                          ),
                          verticalSpacing(8),
                          Text(
                            "Sign in to continue to E-Pharma",
                            style: TextStyle(
                              color: AppColors.textGreyColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),

                    verticalSpacing(40),

                    // Phone Input Field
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
                        hintText: "Enter your phone number (e.g. 01709793260)",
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

                    verticalSpacing(20),

                    // Password Input Field
                    Text(
                      "Password",
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textColorPrimary,
                      ),
                    ),
                    verticalSpacing(8),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      cursorColor: AppColors.primaryColor,
                      decoration: InputDecoration(
                        hintText: "Enter your password",
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.primaryColor,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.greyColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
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
                          return "Please enter your password";
                        }
                        return null;
                      },
                    ),

                    verticalSpacing(10),

                    // Forgot Password link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.forgotPasswordScreen,
                          );
                        },
                        child: Text(
                          "Forgot Password?",
                          style: TextStyle(
                            color: AppColors.primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ),

                    verticalSpacing(20),

                    // Login Button
                    _authController.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          )
                        : AppButton(
                            title: "Login",
                            onClick: _handleLogin,
                            color: AppColors.primaryColor,
                            borderRadius: 12.r,
                          ),

                    verticalSpacing(30),

                    // Don't have an account link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: TextStyle(
                            color: AppColors.textColorSecondary,
                            fontSize: 14.sp,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              AppRoutes.signupScreen,
                            );
                          },
                          child: Text(
                            "Sign Up",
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
