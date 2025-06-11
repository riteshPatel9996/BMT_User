// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class UserModel {
  final String? id;
  final bool? isDeleted;
  final String? name;
  final String? userName;
  final String? email;
  final String? phoneNumber;
  final String? profileImage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserModel({
    this.id,
    this.isDeleted,
    this.name,
    this.userName,
    this.email,
    this.phoneNumber,
    this.profileImage,
    this.createdAt,
    this.updatedAt,
  });

  UserModel copyWith({
    String? id,
    bool? isDeleted,
    String? name,
    String? userName,
    String? email,
    String? phoneNumber,
    String? profileImage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      isDeleted: isDeleted ?? this.isDeleted,
      name: name ?? this.name,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImage: profileImage ?? this.profileImage,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'soft_delete': isDeleted,
      'name': name,
      'username': userName,
      'email': email,
      'phone_number': phoneNumber,
      'profile_url': profileImage,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString(),
      isDeleted: map['soft_delete'] as bool? ?? false,
      name: map['name'] as String?,
      userName: map['username'] as String?,
      email: map['email'] as String?,
      phoneNumber: map['phone_number'] as String?,
      profileImage: map['profile_url'] as String?,
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at']) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, phone: $phoneNumber, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, profileImage: $profileImage, userName: $userName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.isDeleted == isDeleted &&
        other.name == name &&
        other.userName == userName &&
        other.email == email &&
        other.phoneNumber == phoneNumber &&
        other.profileImage == profileImage &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    isDeleted.hashCode ^
    name.hashCode ^
    userName.hashCode ^
    email.hashCode ^
    phoneNumber.hashCode ^
    profileImage.hashCode ^
    createdAt.hashCode ^
    updatedAt.hashCode;
  }
}