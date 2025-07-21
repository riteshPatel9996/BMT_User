class FaqModel {
  final int? id;
  final int? serviceId;
  final String? question;
  final String? answer;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? softDelete;
  final String? key;

  FaqModel({
    this.id,
    this.serviceId,
    this.question,
    this.answer,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.key,
  });

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: json['id'],
      serviceId: json['service_id'],
      question: json['question'],
      answer: json['answer'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      softDelete: json['soft_delete'],
      key: json['key'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service_id': serviceId,
      'question': question,
      'answer': answer,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'key': key,
    };
  }
}
