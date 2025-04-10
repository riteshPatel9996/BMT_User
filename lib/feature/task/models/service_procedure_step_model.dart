// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class ServiceProcedureStepModel {
  int? id;
  int? serviceId;
  String? name;
  String? icon;
  int? stepOrder;
  String? description;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isDeleted;

  ServiceProcedureStepModel({
    this.id,
    this.serviceId,
    this.name,
    this.icon,
    this.stepOrder,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
  });

  ServiceProcedureStepModel copyWith({
    int? id,
    int? serviceId,
    String? name,
    String? icon,
    int? stepOrder,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ServiceProcedureStepModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      stepOrder: stepOrder ?? this.stepOrder,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'name': name,
      'icon': icon,
      'step_order': stepOrder,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }

  factory ServiceProcedureStepModel.fromMap(Map<String, dynamic> map) {
    return ServiceProcedureStepModel(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int?,
      name: map['name'] as String?,
      icon: map['icon'] as String?,
      stepOrder: map['step_order'] as int?,
      description: map['description'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      isDeleted: map['is_deleted'] as bool?,
    );
  }

  String toJson() => json.encode(toMap());

  factory ServiceProcedureStepModel.fromJson(String source) =>
      ServiceProcedureStepModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceProcedureStepModel(id: $id, serviceId: $serviceId, name: $name, icon: $icon, stepOrder: $stepOrder, description: $description, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ServiceProcedureStepModel &&
        other.id == id &&
        other.serviceId == serviceId &&
        other.name == name &&
        other.icon == icon &&
        other.stepOrder == stepOrder &&
        other.description == description &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isDeleted == isDeleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        serviceId.hashCode ^
        name.hashCode ^
        icon.hashCode ^
        stepOrder.hashCode ^
        description.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isDeleted.hashCode;
  }
}
