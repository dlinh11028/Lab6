import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final bool isActive;
  final List<String> roles;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.isActive,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      fullName: json['fullName'] ?? '',
      isActive: json['isActive'] ?? true,
      roles: json['roles'] != null
          ? List<String>.from(json['roles'])
          : [],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'isActive': isActive,
        'roles': roles,
      };

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    bool? isActive,
    List<String>? roles,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      isActive: isActive ?? this.isActive,
      roles: roles ?? this.roles,
    );
  }

  bool get isAdmin => roles.contains('Quản trị viên');
  bool get isManager => roles.contains('Quản lý');

  @override
  List<Object?> get props => [id, email, fullName, isActive, roles];
}
