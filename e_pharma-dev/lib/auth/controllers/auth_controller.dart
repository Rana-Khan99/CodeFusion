import 'package:e_pharma/auth/models/user_model.dart';
import 'package:e_pharma/auth/repositories/auth_repository.dart';
import 'package:e_pharma/core/globals_settings.dart';
import 'package:e_pharma/core/services/shared_preference_service.dart';
import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _repository;

  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;
  UserModel? _currentUser;
  bool _isLoggedIn = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkAuthStatus() async {
    final hasToken = await SharedPrefService.hasToken();
    if (hasToken) {
      _isLoggedIn = true;
      JWT_TOKEN = (await SharedPrefService.getToken()) ?? '';
      _currentUser = await SharedPrefService.getUserData();
      if (_currentUser != null) {
        USER_ID = _currentUser!.id?.toString() ?? '';
        USER_NAME = _currentUser!.name;
        USER_MOBILE = _currentUser!.phone;
      }
    } else {
      _isLoggedIn = false;
    }
    notifyListeners();
  }

  Future<bool> login({
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.login(phone: phone, password: password);

    _setLoading(false);

    if (response.success) {
      _isLoggedIn = true;
      _currentUser = response.user;
      _successMessage = response.message;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String password,
    String? email,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.register(
      name: name,
      phone: phone,
      password: password,
      email: email,
    );

    _setLoading(false);

    if (response.success) {
      if (response.token != null && response.token!.isNotEmpty) {
        _isLoggedIn = true;
        _currentUser = response.user;
      }
      _successMessage = response.message;
      notifyListeners();
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword({required String phone}) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.forgotPassword(phone: phone);

    _setLoading(false);

    if (response.success) {
      _successMessage = response.message;
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> verifyOtp({
    String? id,
    required String phone,
    required String otp,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.verifyOtp(
      id: id,
      phone: phone,
      otp: otp,
    );

    _setLoading(false);

    if (response.success) {
      _successMessage = response.message;
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String phone,
    required String otp,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.resetPassword(
      phone: phone,
      otp: otp,
      newPassword: newPassword,
    );

    _setLoading(false);

    if (response.success) {
      _successMessage = response.message;
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _successMessage = null;

    final response = await _repository.updatePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );

    _setLoading(false);

    if (response.success) {
      _successMessage = response.message;
      return true;
    } else {
      _errorMessage = response.message;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    await _repository.logout();
    _isLoggedIn = false;
    _currentUser = null;
    _setLoading(false);
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
