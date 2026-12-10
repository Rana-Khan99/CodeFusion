import 'user_model.dart';

class AuthResponseModel {
  final bool success;
  final String message;
  final String? token;
  final UserModel? user;
  final dynamic rawData;

  AuthResponseModel({
    required this.success,
    required this.message,
    this.token,
    this.user,
    this.rawData,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    final bool isSuccess = json['success'] is bool
        ? json['success'] as bool
        : (json['status'] == true || json['status'] == 'success' || json['status'] == 200);

    final String message = json['message']?.toString() ??
        (isSuccess ? 'Operation successful' : 'Operation failed');

    String? token;
    dynamic data = json['data'];

    if (data is Map<String, dynamic>) {
      token = data['token']?.toString() ??
          data['access_token']?.toString() ??
          data['jwt']?.toString() ??
          data['bearer_token']?.toString();
    }
    token ??= json['token']?.toString() ??
        json['access_token']?.toString() ??
        json['jwt']?.toString();

    UserModel? user;
    if (data is Map<String, dynamic>) {
      if (data.containsKey('user') && data['user'] is Map<String, dynamic>) {
        user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
      } else if (data.containsKey('name') || data.containsKey('phone')) {
        user = UserModel.fromJson(data);
      }
    } else if (json.containsKey('user') && json['user'] is Map<String, dynamic>) {
      user = UserModel.fromJson(json['user'] as Map<String, dynamic>);
    }

    return AuthResponseModel(
      success: isSuccess,
      message: message,
      token: token,
      user: user,
      rawData: data ?? json,
    );
  }
}
