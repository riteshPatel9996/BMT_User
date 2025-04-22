import 'package:equatable/equatable.dart';

enum OptionType {
  SELECTION,
  COUNTER,
  REDIRECT,
  ZERO_PRICED
}

class OptionModel extends Equatable {
  int? id;
  int? questionId;
  String? title;
  String? description;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDeleted;
  String? note;
  int? linkedServiceId;
  OptionType? optionType;
  num? perUnitPrice;
  int? minUnit;
  num? price;
  String? discountType;
  num? flatDiscount;
  num? percentageDiscount;
  num? finalPrice;
  String? membershipName;

  OptionModel({
    this.id,
    this.questionId,
    this.title,
    this.description,
    this.createdAt,
    this.updatedAt,
    this.softDeleted,
    this.note,
    this.linkedServiceId,
    this.optionType,
    this.perUnitPrice,
    this.minUnit,
    this.price,
    this.discountType,
    this.flatDiscount,
    this.percentageDiscount,
    this.finalPrice,
    this.membershipName,
  });

  OptionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'] as int?;
    questionId = json['question_id'] as int?;
    title = json['title'] as String?;
    description = json['description'] as String?;
    createdAt = json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null;
    updatedAt = json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null;
    softDeleted = json['soft_deleted'] as bool?;
    note = json['note'] as String?;
    linkedServiceId = json['linked_service_id'] as int?;
    optionType = json['option_type'] != null
        ? OptionType.values.firstWhere(
          (e) => e.toString() == 'OptionType.${json['option_type']}',
      orElse: () => OptionType.SELECTION,
    )
        : OptionType.SELECTION;
    perUnitPrice = json['per_unit_price'] as num?;
    minUnit = json['min_unit'] as int?;
    price = json['price'] as num?;
    discountType = json['discount_type'] as String?;
    flatDiscount = json['flat_discount'] as num?;
    percentageDiscount = json['percentage_discount'] as num?;
    finalPrice = json['final_price'] as num?;
    membershipName = json['membership_name'] as String?;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'question_id': questionId,
    'title': title,
    'description': description,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'soft_deleted': softDeleted,
    'note': note,
    'linked_service_id': linkedServiceId,
    'option_type': optionType,
    'per_unit_price': perUnitPrice,
    'min_unit': minUnit,
    'price': price,
    'discount_type': discountType,
    'flat_discount': flatDiscount,
    'percentage_discount': percentageDiscount,
    'final_price': finalPrice,
    'membership_name': membershipName,
  };

  OptionModel copyWith({
    int? id,
    int? questionId,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDeleted,
    String? note,
    int? linkedServiceId,
    OptionType? optionType,
    double? perUnitPrice,
    int? minUnit,
    double? price,
    String? discountType,
    double? flatDiscount,
    double? percentageDiscount,
    double? finalPrice,
    String? membershipName,
  }) {
    return OptionModel(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      softDeleted: softDeleted ?? this.softDeleted,
      note: note ?? this.note,
      linkedServiceId: linkedServiceId ?? this.linkedServiceId,
      optionType: optionType ?? this.optionType,
      perUnitPrice: perUnitPrice ?? this.perUnitPrice,
      minUnit: minUnit ?? this.minUnit,
      price: price ?? this.price,
      discountType: discountType ?? this.discountType,
      flatDiscount: flatDiscount ?? this.flatDiscount,
      percentageDiscount: percentageDiscount ?? this.percentageDiscount,
      finalPrice: finalPrice ?? this.finalPrice,
      membershipName: membershipName ?? this.membershipName,
    );
  }

  @override
  List<Object?> get props => [
    id,
    questionId,
    title,
    description,
    createdAt,
    updatedAt,
    softDeleted,
    note,
    linkedServiceId,
    optionType,
    perUnitPrice,
    minUnit,
    price,
    discountType,
    flatDiscount,
    percentageDiscount,
    finalPrice,
    membershipName,
  ];
}
