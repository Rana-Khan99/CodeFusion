import 'package:e_pharma/auth/forgate_screen/forgate_screen.dart';
import 'package:e_pharma/auth/forgate_screen/newpasset_screen.dart';
import 'package:e_pharma/auth/forgate_screen/otpverify_screen.dart';
import 'package:e_pharma/auth/login_screen/login_screen.dart';
import 'package:e_pharma/auth/signup_screen/signup_screen.dart';
import 'package:e_pharma/feature/home/screens/home_screen.dart';
import 'package:e_pharma/feature/splash/splash_screen.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String dashboard = '/';
  static const String splashScreen = '/splash_screen';
  static const String homeScreen = '/home_screen';
  static const String loginScreen = '/login_screen';
  static const String signupScreen = '/signup_screen';
  static const String forgotPasswordScreen = '/forgot_password_screen';
  static const String otpVerifyScreen = '/otp_verify_screen';
  static const String newPasswordScreen = '/new_password_screen';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      splashScreen: (context) => const SplashScreen(),
      homeScreen: (context) => const HomeScreen(),
      loginScreen: (context) => const LoginScreen(),
      signupScreen: (context) => const SignupScreen(),
      forgotPasswordScreen: (context) => const ForgateScreen(),
      otpVerifyScreen: (context) => const OtpVerifyScreen(),
      newPasswordScreen: (context) => const NewpassetScreen(),
    };
  }
}
