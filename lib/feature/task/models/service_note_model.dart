// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class ServiceNoteModel {
  int? id;
  int? serviceId;
  String? note;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? isDeleted;

  ServiceNoteModel({
    this.id,
    this.serviceId,
    this.note,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
  });

  ServiceNoteModel copyWith({
    int? id,
    int? serviceId,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isDeleted,
  }) {
    return ServiceNoteModel(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'note': note,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_deleted': isDeleted,
    };
  }

  factory ServiceNoteModel.fromMap(Map<String, dynamic> map) {
    return ServiceNoteModel(
      id: map['id'] as int?,
      serviceId: map['service_id'] as int?,
      note: map['note'] as String?,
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

  factory ServiceNoteModel.fromJson(String source) =>
      ServiceNoteModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceNoteModel(id: $id, serviceId: $serviceId, note: $note, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ServiceNoteModel &&
        other.id == id &&
        other.serviceId == serviceId &&
        other.note == note &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.isDeleted == isDeleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        serviceId.hashCode ^
        note.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode ^
        isDeleted.hashCode;
  }
}
