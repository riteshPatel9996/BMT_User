// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class TaskmanRatingModel {
  final int id;
  final int taskmanId;
  final List<String> quickOptions;
  final int rating;
  final String description;
  final String? userId;
  final String userName;
  final DateTime createdAt;
  final DateTime updatedAt;
  TaskmanRatingModel({
    required this.id,
    required this.taskmanId,
    required this.quickOptions,
    required this.rating,
    required this.description,
    required this.userId,
    required this.userName,
    required this.createdAt,
    required this.updatedAt,
  });

  TaskmanRatingModel copyWith({
    int? id,
    int? taskmanId,
    List<String>? quickOptions,
    int? rating,
    String? description,
    String? userId,
    String? userName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskmanRatingModel(
      id: id ?? this.id,
      taskmanId: taskmanId ?? this.taskmanId,
      quickOptions: quickOptions ?? this.quickOptions,
      rating: rating ?? this.rating,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'taskmanId': taskmanId,
      'quickOptions': quickOptions,
      'rating': rating,
      'description': description,
      'userId': userId,
      'userName': userName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TaskmanRatingModel.fromMap(Map<String, dynamic> map) {
    return TaskmanRatingModel(
      id: map['id'] as int,
      taskmanId: map['taskman_id'] as int,
      quickOptions: map['quick_options'] != null
          ? List<String>.from(map['quick_options'])
          : [],
      rating: map['rating'] as int,
      description: map['description'] as String,
      userId: map['user_id'] != null ? map['user_id'] as String : null,
      userName: map['user_name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(map['updated_at'] as String).toLocal(),
    );
  }

  String toJson() => json.encode(toMap());

  factory TaskmanRatingModel.fromJson(String source) =>
      TaskmanRatingModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'TaskmanRatingModel(id: $id, taskmanId: $taskmanId, quickOptions: $quickOptions, rating: $rating, description: $description, userId: $userId, userName: $userName, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is TaskmanRatingModel &&
        other.id == id &&
        other.taskmanId == taskmanId &&
        other.quickOptions == quickOptions &&
        other.rating == rating &&
        other.description == description &&
        other.userId == userId &&
        other.userName == userName &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        taskmanId.hashCode ^
        quickOptions.hashCode ^
        rating.hashCode ^
        description.hashCode ^
        userId.hashCode ^
        userName.hashCode ^
        createdAt.hashCode ^
        updatedAt.hashCode;
  }
}
