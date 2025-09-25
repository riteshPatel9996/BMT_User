import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CategoryModel extends Equatable {
  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool softDelete;
  final int? cancellationPolicyId;
  final String? imageUrl;
  final String? iconSvg;
  final IconData? fallbackIcon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.softDelete,
    this.cancellationPolicyId,
    this.imageUrl,
    this.iconSvg,
    this.fallbackIcon,
  });

  CategoryModel copyWith({
    int? id,
    String? name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDelete,
    int? cancellationPolicyId,
    String? imageUrl,
    String? iconSvg,
    IconData? fallbackIcon,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      softDelete: softDelete ?? this.softDelete,
      cancellationPolicyId: cancellationPolicyId ?? this.cancellationPolicyId,
      imageUrl: imageUrl ?? this.imageUrl,
      iconSvg: iconSvg ?? this.iconSvg,
      fallbackIcon: fallbackIcon ?? this.fallbackIcon,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'soft_delete': softDelete,
      'cancellation_policy_id': cancellationPolicyId,
      'image_url': imageUrl,
      'icon_svg': iconSvg,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      softDelete: map['soft_delete'] as bool,
      cancellationPolicyId: map['cancellation_policy_id'] as int?,
      imageUrl: map['image_url'] as String?,
      iconSvg: map['icon_svg'] as String?,
      fallbackIcon: Icons.category,
    );
  }

  String toJson() => json.encode(toMap());

  factory CategoryModel.fromJson(String source) =>
      CategoryModel.fromMap(json.decode(source) as Map<String, dynamic>);



  // Helper method to check if category has a cancellation policy
  bool get hasCancellationPolicy => cancellationPolicyId != null;

  @override
  String toString() {
    return 'CategoryModel(id: $id, name: $name, description: $description, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, cancellationPolicyId: $cancellationPolicyId, imageUrl: $imageUrl, iconSvg: $iconSvg, fallbackIcon: $fallbackIcon)';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    createdAt,
    updatedAt,
    softDelete,
    cancellationPolicyId,
    imageUrl,
    iconSvg,
    fallbackIcon,
  ];
}