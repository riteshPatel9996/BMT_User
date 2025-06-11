import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  final bool softDelete;
  final DateTime? updatedAt;
  final IconData? icon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.softDelete,
    this.updatedAt,
    this.icon,
  });

  CategoryModel copyWith({
    int? id,
    String? name,
    String? description,
    DateTime? createdAt,
    bool? softDelete,
    DateTime? updatedAt,
    IconData? icon,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      softDelete: softDelete ?? this.softDelete,
      updatedAt: updatedAt ?? this.updatedAt,
      icon: icon ?? this.icon,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'soft_delete': softDelete,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      softDelete: map['soft_delete'] as bool,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      icon: Icons.category,
    );
  }

  String toJson() => json.encode(toMap());

  factory CategoryModel.fromJson(String source) =>
      CategoryModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, description: $description, createdAt: $createdAt, softDelete: $softDelete, updatedAt: $updatedAt, icon: $icon)';
  }

  @override
  List<Object?> get props => [id, name, description, createdAt, softDelete, updatedAt, icon];
}