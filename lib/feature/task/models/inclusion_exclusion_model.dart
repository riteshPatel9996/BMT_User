// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class InclusionExclusionModel {
  int? id;
  int? serviceId;
  String? itemId;
  String? planId;
  String? name;
  bool? inclusion;
  String? note;
  String? planName;
  String? description;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isDeleted;

  InclusionExclusionModel({
    this.id,
    this.serviceId,
    this.name,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
    this.itemId,
    this.inclusion,
    this.note,
    this.planId,
    this.planName,
  });

  InclusionExclusionModel copyWith({
    int? id,
    int? serviceId,
    String? name,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
    String? itemId,
    bool? inclusion,
    String? note,
    String? planId,
    String? planName,
  }) {
    return InclusionExclusionModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
      itemId: itemId ?? this.itemId,
      inclusion: inclusion ?? this.inclusion,
      note: note ?? this.note,
      planId: planId ?? this.planId,
      planName: planName ?? this.planName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'name': name,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': isDeleted,
      'item_id': itemId,
      'inclusion': inclusion,
      'note': note,
      'plan_id': planId,
      'plan_name': planName,
    };
  }

  factory InclusionExclusionModel.fromMap(Map<String, dynamic> map) {
    return InclusionExclusionModel(
      id: map['id'] is int ? map['id'] : int.tryParse('${map['id']}'),
      serviceId: map['service_id'] is int
          ? map['service_id']
          : int.tryParse('${map['service_id']}'),
      name: map['name']?.toString(),
      description: map['description']?.toString(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      isDeleted: map['soft_delete'] == 1 || map['soft_delete'] == true,
      itemId: map['item_id']?.toString(),
      inclusion: map['inclusion'] == 1 || map['inclusion'] == true,
      note: map['note']?.toString(),
      planId: map['plan_id']?.toString(),
      planName: map['plan_name']?.toString(),
    );
  }

  String toJson() => json.encode(toMap());

  factory InclusionExclusionModel.fromJson(String source) =>
      InclusionExclusionModel.fromMap(json.decode(source));

  static List<InclusionExclusionModel> listFromJson(String source) {
    final List<dynamic> jsonData = json.decode(source);
    return jsonData.map((e) => InclusionExclusionModel.fromMap(e)).toList();
  }

  static String listToJson(List<InclusionExclusionModel> list) {
    return json.encode(list.map((e) => e.toMap()).toList());
  }

  @override
  String toString() {
    return 'InclusionExclusionModel(id: $id, serviceId: $serviceId, name: $name, description: $description, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, itemId: $itemId, inclusion: $inclusion, note: $note, planId: $planId, planName: $planName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is InclusionExclusionModel &&
        other.id == id &&
        other.serviceId == serviceId &&
        other.name == name &&
        other.description == description &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isDeleted == isDeleted &&
        other.itemId == itemId &&
        other.inclusion == inclusion &&
        other.note == note &&
        other.planId == planId &&
        other.planName == planName;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        serviceId.hashCode ^
        name.hashCode ^
        description.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isDeleted.hashCode ^
        itemId.hashCode ^
        inclusion.hashCode ^
        note.hashCode ^
        planId.hashCode ^
        planName.hashCode;
  }
}
