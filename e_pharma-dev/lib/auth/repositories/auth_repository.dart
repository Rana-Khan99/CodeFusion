import 'package:e_pharma/auth/models/auth_response_model.dart';
import 'package:e_pharma/core/configs/api_endpoints.dart';
import 'package:e_pharma/core/globals_settings.dart';
import 'package:e_pharma/core/services/network/api_response.dart';
import 'package:e_pharma/core/services/network/api_service.dart';
import 'package:e_pharma/core/services/shared_preference_service.dart';

class AuthRepository {
  final ApiService _apiService;

  AuthRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  /// Handles user password login using Dio
  /// Path: user/authentication/password-login?phone=...&password=...
  Future<AuthResponseModel> login({
    required String phone,
    required String password,
  }) async {
    final params = {
      'phone': phone.trim(),
      'password': password.trim(),
    };

    final response = await _apiService.post(
      ApiEndpoints.login,
      queryParameters: params,
      data: params,
    );

    return _processAuthResponse(response);
  }

  /// Handles user registration
  /// Path: user/authentication/registration
  Future<AuthResponseModel> register({
    required String name,
    required String phone,
    required String password,
    String? email,
  }) async {
    final params = <String, dynamic>{
      'name': name.trim(),
      'phone': phone.trim(),
      'password': password.trim(),
      'password_confirmation': password.trim(),
      if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
    };

    final response = await _apiService.post(
      ApiEndpoints.register,
      queryParameters: params,
      data: params,
    );

    return _processAuthResponse(response);
  }

  /// Sends forgot password request (OTP request)
  Future<AuthResponseModel> forgotPassword({
    required String phone,
  }) async {
    final params = {'phone': phone.trim()};

    final response = await _apiService.post(
      ApiEndpoints.forgotPassword,
      queryParameters: params,
      data: params,
    );

    return _parseGenericResponse(response);
  }

  /// Verifies OTP code
  /// Path: user/authentication/forgot-password/verify-otp?id=...&otp=...
  Future<AuthResponseModel> verifyOtp({
    String? id,
    required String phone,
    required String otp,
  }) async {
    final params = <String, dynamic>{
      if (id != null && id.isNotEmpty) 'id': id,
      'phone': phone.trim(),
      'otp': otp.trim(),
    };

    final response = await _apiService.post(
      ApiEndpoints.forgotPasswordVerifyOtp,
      queryParameters: params,
      data: params,
    );

    return _parseGenericResponse(response);
  }

  /// Resets user password after OTP verification
  Future<AuthResponseModel> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    final params = <String, dynamic>{
      'phone': phone.trim(),
      'otp': otp.trim(),
      'password': newPassword.trim(),
      'password_confirmation': newPassword.trim(),
      'new_password': newPassword.trim(),
      'new_password_confirmation': newPassword.trim(),
    };

    final response = await _apiService.post(
      ApiEndpoints.forgotPasswordSubmit,
      queryParameters: params,
      data: params,
    );

    return _parseGenericResponse(response);
  }

  /// Updates profile password
  /// Path: user/profile/password/update?old_password=...&new_password=...&new_password_confirmation=...
  Future<AuthResponseModel> updatePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final params = {
      'old_password': oldPassword.trim(),
      'new_password': newPassword.trim(),
      'new_password_confirmation': confirmPassword.trim(),
    };

    final response = await _apiService.post(
      ApiEndpoints.passwordUpdate,
      queryParameters: params,
      data: params,
    );

    return _parseGenericResponse(response);
  }

  /// Logout user and clear local token/user session
  Future<void> logout() async {
    try {
      await _apiService.post(ApiEndpoints.logout);
    } catch (_) {}
    await SharedPrefService.clearAuthData();
    JWT_TOKEN = '';
    USER_ID = '';
    USER_NAME = '';
    USER_MOBILE = '';
  }

  Future<AuthResponseModel> _processAuthResponse(
      ApiResponse<dynamic> response) async {
    if (!response.success) {
      return AuthResponseModel(
        success: false,
        message: response.message,
      );
    }

    final rawData = response.data;
    if (rawData is Map<String, dynamic>) {
      final authModel = AuthResponseModel.fromJson(rawData);

      if (authModel.token != null && authModel.token!.isNotEmpty) {
        await SharedPrefService.saveToken(authModel.token);
        JWT_TOKEN = authModel.token!;
      }

      if (authModel.user != null) {
        await SharedPrefService.saveUserData(authModel.user);
        USER_ID = authModel.user!.id?.toString() ?? '';
        USER_NAME = authModel.user!.name;
        USER_MOBILE = authModel.user!.phone;
      }

      return authModel;
    }

    return AuthResponseModel(
      success: true,
      message: response.message,
    );
  }

  AuthResponseModel _parseGenericResponse(ApiResponse<dynamic> response) {
    if (!response.success) {
      return AuthResponseModel(
        success: false,
        message: response.message,
      );
    }

    final rawData = response.data;
    if (rawData is Map<String, dynamic>) {
      return AuthResponseModel.fromJson(rawData);
    }

    return AuthResponseModel(
      success: true,
      message: response.message,
    );
  }
}
