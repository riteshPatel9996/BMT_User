// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class ServiceBannerImageModel {
  int? id;
  int? serviceId;
  String? imageUrl;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  int? packageId;

  ServiceBannerImageModel({
    this.id,
    this.serviceId,
    this.imageUrl,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.packageId,
  });

  ServiceBannerImageModel copyWith({
    int? id,
    int? serviceId,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDelete,
    int? packageId,
  }) {
    return ServiceBannerImageModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      softDelete: softDelete ?? this.softDelete,
      packageId: packageId ?? this.packageId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'image_url': imageUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'package_id': packageId,
    };
  }

  factory ServiceBannerImageModel.fromMap(Map<String, dynamic> map) {
    return ServiceBannerImageModel(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int?,
      imageUrl: map['image_url'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      softDelete: map['soft_delete'] as bool?,
      packageId: map['package_id'] as int?,
    );
  }

  String toJson() => json.encode(toMap());

  factory ServiceBannerImageModel.fromJson(String source) =>
      ServiceBannerImageModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceImageModel(id: $id, serviceId: $serviceId, imageUrl: $imageUrl, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, packageId: $packageId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ServiceBannerImageModel &&
        other.id == id &&
        other.serviceId == serviceId &&
        other.imageUrl == imageUrl &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.softDelete == softDelete &&
        other.packageId == packageId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    serviceId.hashCode ^
    imageUrl.hashCode ^
    createdAt.hashCode ^
    updatedAt.hashCode ^
    softDelete.hashCode ^
    packageId.hashCode;
  }
}
