// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';
import 'package:bookmytask/feature/task/models/service_model.dart';

class PricingDetail {
  final double? price;
  final String? unitLabel;
  final int? questionOptionId;
  final String? optionName;
  final int? optionId;
  final double? preBookingFinalPrice;
  final double? finalPrice;
  final String? discountType;
  final double? discountValue;
  final int? serviceId;
  final String? serviceName;

  PricingDetail({
    this.price,
    this.unitLabel,
    this.questionOptionId,
    this.optionName,
    this.optionId,
    this.preBookingFinalPrice,
    this.finalPrice,
    this.discountType,
    this.discountValue,
    this.serviceId,
    this.serviceName,
  });

  factory PricingDetail.fromJson(Map<String, dynamic> json) {
    return PricingDetail(
      price: (json['price'] as num?)?.toDouble(),
      unitLabel: json['unit_label'] as String?,
      questionOptionId: json['question_option_id'] as int?,
      optionName: json['option_name'] as String?,
      optionId: json['option_id'] as int?,
      preBookingFinalPrice: (json['pre_booking_final_price'] as num?)?.toDouble(),
      finalPrice: (json['final_price'] as num?)?.toDouble(),
      discountType: json['discount_type'] as String?,
      discountValue: (json['discount_value'] as num?)?.toDouble(),
      serviceId: json['service_id'] as int?,
      serviceName: json['service_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'price': price,
      'unit_label': unitLabel,
      'question_option_id': questionOptionId,
      'option_name': optionName,
      'option_id': optionId,
      'pre_booking_final_price': preBookingFinalPrice,
      'final_price': finalPrice,
      'discount_type': discountType,
      'discount_value': discountValue,
      'service_id': serviceId,
      'service_name': serviceName,
    };
  }
}

class LinkedService {
  final int? serviceId;
  final String? serviceName;

  LinkedService({
    this.serviceId,
    this.serviceName,
  });

  factory LinkedService.fromJson(Map<String, dynamic> json) {
    return LinkedService(
      serviceId: json['service_id'] as int?,
      serviceName: json['service_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'service_name': serviceName,
    };
  }
}

class AddOnModel {
  int? id;
  String? name;
  String? description;
  int? serviceId;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  String? pricingModel;
  List<PricingDetail>? pricingDetails;
  List<LinkedService>? linkedServices;
  String? membershipName;

  AddOnModel({
    this.id,
    this.name,
    this.description,
    this.serviceId,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.pricingModel,
    this.pricingDetails,
    this.linkedServices,
    this.membershipName,
  });

  // Get the membership type enum from the string value
  MembershipType? get membershipType =>
      MembershipTypeExtension.fromLabel(membershipName);

  // Set the membership name from the enum
  void setMembershipType(MembershipType type) {
    membershipName = type.label;
  }

  // Get addon type enum from pricing model
  AddonType? get addonType => AddonTypeExtension.fromPricingModel(pricingModel);

  // Get the first pricing detail (for backward compatibility)
  PricingDetail? get firstPricingDetail => 
      pricingDetails?.isNotEmpty == true ? pricingDetails!.first : null;

  // Get price from first pricing detail
  double? get price => firstPricingDetail?.price;

  // Get pre booking final price from first pricing detail
  double? get preBookingFinalPrice => firstPricingDetail?.preBookingFinalPrice;

  // Get unit label from first pricing detail
  String? get unitLabel => firstPricingDetail?.unitLabel;

  AddOnModel copyWith({
    int? id,
    String? name,
    String? description,
    int? serviceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDelete,
    String? pricingModel,
    List<PricingDetail>? pricingDetails,
    List<LinkedService>? linkedServices,
    String? membershipName,
  }) {
    return AddOnModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      serviceId: serviceId ?? this.serviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      softDelete: softDelete ?? this.softDelete,
      pricingModel: pricingModel ?? this.pricingModel,
      pricingDetails: pricingDetails ?? this.pricingDetails,
      linkedServices: linkedServices ?? this.linkedServices,
      membershipName: membershipName ?? this.membershipName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'service_id': serviceId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'pricing_model': pricingModel,
      'pricing_details': pricingDetails?.map((x) => x.toJson()).toList(),
      'linked_services': linkedServices?.map((x) => x.toJson()).toList(),
      'membership_name': membershipName,
    };
  }

  factory AddOnModel.fromMap(Map<String, dynamic> map) {
    return AddOnModel(
      id: map['id'] as int?,
      name: map['name'] as String?,
      description: map['description'] as String?,
      serviceId: map['service_id'] as int?,
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      softDelete: map['soft_delete'] as bool?,
      pricingModel: map['pricing_model'] as String?,
      pricingDetails: map['pricing_details'] != null
          ? List<PricingDetail>.from(
              (map['pricing_details'] as List).map((x) => PricingDetail.fromJson(x)))
          : null,
      linkedServices: map['linked_services'] != null
          ? List<LinkedService>.from(
              (map['linked_services'] as List).map((x) => LinkedService.fromJson(x)))
          : null,
      membershipName: map['membership_name'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddOnModel.fromJson(String source) =>
      AddOnModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddOnModel(id: $id, name: $name, description: $description, serviceId: $serviceId, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, pricingModel: $pricingModel, pricingDetails: $pricingDetails, linkedServices: $linkedServices, membershipName: $membershipName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is AddOnModel &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.serviceId == serviceId &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt &&
        other.softDelete == softDelete &&
        other.pricingModel == pricingModel &&
        other.pricingDetails == pricingDetails &&
        other.linkedServices == linkedServices &&
        other.membershipName == membershipName;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    name.hashCode ^
    description.hashCode ^
    serviceId.hashCode ^
    createdAt.hashCode ^
    updatedAt.hashCode ^
    softDelete.hashCode ^
    pricingModel.hashCode ^
    pricingDetails.hashCode ^
    linkedServices.hashCode ^
    membershipName.hashCode;
  }
}

enum MembershipType {
  clubMembers,
  general,
  enterprise,
}

enum AddonType {
  direct,
  typeBased,
  optionBased,
  countBased,
  multipleServices,
}

extension MembershipTypeExtension on MembershipType {
  String get label {
    switch (this) {
      case MembershipType.clubMembers:
        return 'Club Members';
      case MembershipType.general:
        return 'General';
      case MembershipType.enterprise:
        return 'Enterprise';
    }
  }

  static MembershipType? fromLabel(String? label) {
    switch (label) {
      case 'Club Members':
      case 'CLUB_MEMBERS':
        return MembershipType.clubMembers;
      case 'General':
      case 'GENERAL':
        return MembershipType.general;
      case 'Enterprise':
      case 'ENTERPRISE':
        return MembershipType.enterprise;
      default:
        return null;
    }
  }
}

extension AddonTypeExtension on AddonType {
  String get pricingModel {
    switch (this) {
      case AddonType.direct:
        return 'DIRECT';
      case AddonType.typeBased:
        return 'TYPE_BASED';
      case AddonType.optionBased:
        return 'OPTION_BASED';
      case AddonType.countBased:
        return 'COUNT_BASED';
      case AddonType.multipleServices:
        return 'MULTIPLE_SERVICES';
    }
  }

  static AddonType? fromPricingModel(String? pricingModel) {
    switch (pricingModel) {
      case 'DIRECT':
        return AddonType.direct;
      case 'TYPE_BASED':
        return AddonType.typeBased;
      case 'OPTION_BASED':
        return AddonType.optionBased;
      case 'COUNT_BASED':
        return AddonType.countBased;
      case 'MULTIPLE_SERVICES':
        return AddonType.multipleServices;
      default:
        return null;
    }
  }
}