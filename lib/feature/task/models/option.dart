enum OptionType {
  SELECTION,
  COUNTER,
  REDIRECT,
  ZERO_PRICED
}

class OptionModel {
  int? id;
  int? questionId;
  String? title;
  String? description;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  String? note;
  int? linkedServiceId;
  OptionType? optionType;
  num? perUnitPrice;
  int? minUnit;
  num? price;

  OptionModel({
    this.id,
    this.questionId,
    this.title,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.note,
    this.linkedServiceId,
    this.optionType,
    this.perUnitPrice,
    this.minUnit,
    this.price,
  });

  static OptionModel fromJson(Map<String, dynamic> json) {
    return OptionModel(
      id: json['id'],
      questionId: json['question_id'],
      title: json['title'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      softDelete: json['soft_delete'],
      note: json['note'],
      linkedServiceId: json['linked_service_id'],
      optionType: json['option_type'] != null
          ? OptionType.values.firstWhere(
            (e) => e.toString() == 'OptionType.${json['option_type']}',
        orElse: () => OptionType.SELECTION,
      )
          : OptionType.SELECTION,
      perUnitPrice: json['per_unit_price'],
      minUnit: json['min_unit'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question_id': questionId,
      'title': title,
      'description': description,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'note': note,
      'linked_service_id': linkedServiceId,
      'option_type': optionType,
      'per_unit_price': perUnitPrice,
      'min_unit': minUnit,
      'price': price,
    };
  }
}
