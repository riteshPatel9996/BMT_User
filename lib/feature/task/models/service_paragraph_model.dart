import 'dart:convert';

class ServiceParagraphModel {
  int? id;
  int? serviceId;
  String? paragraph;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  int? packageId;

  ServiceParagraphModel({
    this.id,
    this.serviceId,
    this.paragraph,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.packageId,
  });

  ServiceParagraphModel copyWith({
    int? id,
    int? serviceId,
    String? paragraph,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDelete,
    int? packageId,
  }) {
    return ServiceParagraphModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      paragraph: paragraph ?? this.paragraph,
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
      'paragraph': paragraph,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'package_id': packageId,
    };
  }

  factory ServiceParagraphModel.fromMap(Map<String, dynamic> map) {
    return ServiceParagraphModel(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int?,
      paragraph: map['paragraph'] as String?,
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

  factory ServiceParagraphModel.fromJson(String source) =>
      ServiceParagraphModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceParagraphModel(id: $id, serviceId: $serviceId, paragraph: $paragraph, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, packageId: $packageId)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ServiceParagraphModel &&
        other.id == id &&
        other.serviceId == serviceId &&
        other.paragraph == paragraph &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.softDelete == softDelete &&
        other.packageId == packageId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    serviceId.hashCode ^
    paragraph.hashCode ^
    createdAt.hashCode ^
    updatedAt.hashCode ^
    softDelete.hashCode ^
    packageId.hashCode;
  }
}