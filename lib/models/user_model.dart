class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'admin' or 'customer'

  UserModel({required this.uid, required this.name, required this.email, required this.phone, required this.role});

  factory UserModel.fromMap(Map<String, dynamic> data) {
    return UserModel(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      role: data['role'] ?? 'customer',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
    };
  }
}