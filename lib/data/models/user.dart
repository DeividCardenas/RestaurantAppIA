import '../../core/constants.dart';

class AppUser {
  final String id;
  final String role;
  final String name;
  final String? phone;
  final String? email;
  final String? password;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.role,
    required this.name,
    this.phone,
    this.email,
    this.password,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? '',
      role: json['role'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'],
      email: json['email'],
      password: json['password'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper methods
  bool get isManager => role == AppConstants.roleManager;
  bool get isWaiter => role == AppConstants.roleWaiter;
  bool get isCook => role == AppConstants.roleCook;
  bool get isCashier => role == AppConstants.roleCashier;
}