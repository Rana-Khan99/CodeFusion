class UserModel {
  final int? id;
  final String name;
  final String? email;
  final String phone;
  final String? image;
  final String? address;
  final String? role;

  UserModel({
    this.id,
    required this.name,
    this.email,
    required this.phone,
    this.image,
    this.address,
    this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json.containsKey('user') && json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : json;

    return UserModel(
      id: data['id'] is int
          ? data['id'] as int
          : int.tryParse(data['id']?.toString() ?? ''),
      name: data['name']?.toString() ??
          data['user_name']?.toString() ??
          data['full_name']?.toString() ??
          '',
      email: data['email']?.toString(),
      phone: data['phone']?.toString() ??
          data['mobile']?.toString() ??
          data['phone_number']?.toString() ??
          '',
      image: data['image']?.toString() ??
          data['avatar']?.toString() ??
          data['profile_image']?.toString() ??
          '',
      address: data['address']?.toString() ?? '',
      role: data['role']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'image': image,
      'address': address,
      'role': role,
    };
  }
}
