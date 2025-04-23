class QuestionModel {
  int? id;
  String? title;
  String? description;
  String? notes;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  int? parentQuestionId;
  int? parentOptionId;
  int? serviceId;

  QuestionModel({
    this.id,
    this.title,
    this.description,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.parentQuestionId,
    this.parentOptionId,
    this.serviceId,
  });

  static QuestionModel fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      notes: json['notes'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      softDelete: json['soft_delete'],
      parentQuestionId: json['parent_question_id'],
      parentOptionId: json['parent_option_id'],
      serviceId: json['service_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'parent_question_id': parentQuestionId,
      'parent_option_id': parentOptionId,
      'service_id': serviceId,
    };
  }
}