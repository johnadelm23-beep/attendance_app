import 'package:cloud_firestore/cloud_firestore.dart';

class UserRole {
  UserRole._();

  static const String employee = 'employee';
  static const String manager = 'manager';

  static bool isValid(String? role) => role == employee || role == manager;
}

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  bool get isManager => role == UserRole.manager;
  bool get isEmployee => role == UserRole.employee;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: (json['uid'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
