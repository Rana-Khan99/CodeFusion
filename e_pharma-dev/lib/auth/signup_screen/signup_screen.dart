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

class SignupScreen extends StatefulWidget {
  final AuthController? controller;

  const SignupScreen({super.key, this.controller});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  late final AuthController _authController;
  late final bool _ownsController;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _authController = widget.controller ?? AuthController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    if (_ownsController) {
      _authController.dispose();
    }
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    final success = await _authController.register(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text.trim(),
      email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
    );

    if (!mounted) return;

    if (success) {
      final msg = _authController.successMessage ?? "Your registration is successful";
      toastMessage(
        msg,
        AppColors.greenColor,
        AppColors.whiteColor,
        ToastGravity.BOTTOM,
      );
      if (_authController.isLoggedIn) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.homeScreen,
          (route) => false,
        );
      } else {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.loginScreen,
          (route) => false,
          arguments: {'phone': _phoneController.text.trim()},
        );
      }
    } else {
      final error = _authController.errorMessage ?? "Registration failed. Please try again.";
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
                vertical: AppDimensions.PADDING_SIZE_SMALL.h,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Text(
                            "Create Account",
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 24.sp,
                                ),
                          ),
                          verticalSpacing(6),
                          Text(
                            "Fill details to register a new account",
                            style: TextStyle(
                              color: AppColors.textGreyColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        ],
                      ),
                    ),

                    verticalSpacing(30),

                    // Full Name Input
                    _buildLabel("Full Name"),
                    verticalSpacing(6),
                    TextFormField(
                      controller: _nameController,
                      cursorColor: AppColors.primaryColor,
                      decoration: _buildInputDecoration(
                        hint: "Enter your full name",
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter your name";
                        }
                        return null;
                      },
                    ),

                    verticalSpacing(16),

                    // Phone Number Input
                    _buildLabel("Phone Number"),
                    verticalSpacing(6),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      cursorColor: AppColors.primaryColor,
                      decoration: _buildInputDecoration(
                        hint: "Enter your 11-digit phone number",
                        icon: Icons.phone_android_rounded,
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

                    verticalSpacing(16),

                    // Email Input (Optional)
                    _buildLabel("Email Address (Optional)"),
                    verticalSpacing(6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      cursorColor: AppColors.primaryColor,
                      decoration: _buildInputDecoration(
                        hint: "Enter your email address",
                        icon: Icons.email_outlined,
                      ),
                    ),

                    verticalSpacing(16),

                    // Password Input
                    _buildLabel("Password"),
                    verticalSpacing(6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      cursorColor: AppColors.primaryColor,
                      decoration: _buildInputDecoration(
                        hint: "Create a password (min 6 characters)",
                        icon: Icons.lock_outline_rounded,
                        suffix: IconButton(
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
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please enter a password";
                        }
                        if (value.trim().length < 6) {
                          return "Password must be at least 6 characters";
                        }
                        return null;
                      },
                    ),

                    verticalSpacing(16),

                    // Confirm Password Input
                    _buildLabel("Confirm Password"),
                    verticalSpacing(6),
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      cursorColor: AppColors.primaryColor,
                      decoration: _buildInputDecoration(
                        hint: "Re-enter your password",
                        icon: Icons.lock_reset_rounded,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: AppColors.greyColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Please confirm your password";
                        }
                        if (value.trim() != _passwordController.text.trim()) {
                          return "Passwords do not match";
                        }
                        return null;
                      },
                    ),

                    verticalSpacing(30),

                    // Sign Up Button
                    _authController.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          )
                        : AppButton(
                            title: "Sign Up",
                            onClick: _handleSignup,
                            color: AppColors.primaryColor,
                            borderRadius: 12.r,
                          ),

                    verticalSpacing(20),

                    // Already have an account row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Already have an account? ",
                          style: TextStyle(
                            color: AppColors.textColorSecondary,
                            fontSize: 14.sp,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Text(
                            "Login",
                            style: TextStyle(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    verticalSpacing(20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.textColorPrimary,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primaryColor),
      suffixIcon: suffix,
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
    );
  }
}
