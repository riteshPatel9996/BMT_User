// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isDeleted;
  final bool isActive;
  final String profileImage;
  final String userName;
  final List<String> firebaseTokens;
  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.createdAt,
    required this.updatedAt,
    required this.isDeleted,
    required this.isActive,
    required this.profileImage,
    required this.userName,
    required this.firebaseTokens,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    bool? isActive,
    String? profileImage,
    String? userName,
    List<String>? firebaseTokens,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      isActive: isActive ?? this.isActive,
      profileImage: profileImage ?? this.profileImage,
      userName: userName ?? this.userName,
      firebaseTokens: firebaseTokens ?? this.firebaseTokens,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDeleted': isDeleted,
      'isActive': isActive,
      'profileImage': profileImage,
      'userName': userName,
      'firebaseTokens': firebaseTokens,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      isDeleted: map['isDeleted'] as bool,
      isActive: map['isActive'] as bool,
      profileImage: map['profileImage'] as String,
      userName: map['userName'] as String,
      firebaseTokens:
          List<String>.from((map['firebaseTokens'] as List<dynamic>)),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserModel.fromJson(String source) =>
      UserModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'UserModel(id: $id, name: $name, email: $email, phone: $phone, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, isActive: $isActive, profileImage: $profileImage, userName: $userName, firebaseTokens: $firebaseTokens)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserModel &&
        other.id == id &&
        other.name == name &&
        other.email == email &&
        other.phone == phone &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isDeleted == isDeleted &&
        other.isActive == isActive &&
        other.profileImage == profileImage &&
        other.userName == userName &&
        listEquals(other.firebaseTokens, firebaseTokens);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        email.hashCode ^
        phone.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isDeleted.hashCode ^
        isActive.hashCode ^
        profileImage.hashCode ^
        userName.hashCode ^
        firebaseTokens.hashCode;
  }
}
