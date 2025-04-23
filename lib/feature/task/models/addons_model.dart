// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';
import 'package:bookmytask/feature/task/models/service_model.dart';


class AddOnModel {
  int? id;
  String? name;
  String? description;
  int? serviceId;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool? softDelete;
  double? price;
  String? discountType;
  double? discountValue;
  double? preBookingFinalPrice;
  double? finalPrice;
  String? membershipName;
  ServiceModel? service;

  AddOnModel({
    this.id,
    this.name,
    this.description,
    this.serviceId,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.price,
    this.discountType,
    this.discountValue,
    this.preBookingFinalPrice,
    this.finalPrice,
    this.membershipName,
    this.service,
  });

  // Get the membership type enum from the string value
  MembershipType? get membershipType =>
      MembershipTypeExtension.fromLabel(membershipName);

  // Set the membership name from the enum
  void setMembershipType(MembershipType type) {
    membershipName = type.label;
  }

  AddOnModel copyWith({
    int? id,
    String? name,
    String? description,
    int? serviceId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? softDelete,
    double? price,
    String? discountType,
    double? discountValue,
    double? preBookingFinalPrice,
    double? finalPrice,
    String? membershipName,
    ServiceModel? service,
  }) {
    return AddOnModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      serviceId: serviceId ?? this.serviceId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      softDelete: softDelete ?? this.softDelete,
      price: price ?? this.price,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      preBookingFinalPrice: preBookingFinalPrice ?? this.preBookingFinalPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      membershipName: membershipName ?? this.membershipName,
      service: service ?? this.service,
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
      'price': price,
      'discount_type': discountType,
      'discount_value': discountValue,
      'pre_booking_final_price': preBookingFinalPrice,
      'final_price': finalPrice,
      'membership_name': membershipName,
      'service': service?.toJson(),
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
      price: (map['price'] as num?)?.toDouble(),
      discountType: map['discount_type'] as String?,
      discountValue: (map['discount_value'] as num?)?.toDouble(),
      preBookingFinalPrice:
      (map['pre_booking_final_price'] as num?)?.toDouble(),
      finalPrice: (map['final_price'] as num?)?.toDouble(),
      membershipName: map['membership_name'] as String?,
      service: map['service'] != null ? ServiceModel.fromJson(map['service']) : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddOnModel.fromJson(String source) =>
      AddOnModel.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddOnModel(id: $id, name: $name, description: $description, serviceId: $serviceId, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, price: $price, discountType: $discountType, discountValue: $discountValue, preBookingFinalPrice: $preBookingFinalPrice, finalPrice: $finalPrice, membershipName: $membershipName, service: $service)';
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
        other.price == price &&
        other.discountType == discountType &&
        other.discountValue == discountValue &&
        other.preBookingFinalPrice == preBookingFinalPrice &&
        other.finalPrice == finalPrice &&
        other.membershipName == membershipName &&
        other.service == service;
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
    price.hashCode ^
    discountType.hashCode ^
    discountValue.hashCode ^
    preBookingFinalPrice.hashCode ^
    finalPrice.hashCode ^
    membershipName.hashCode ^
    service.hashCode;
  }
}

enum MembershipType {
  clubMembers,
  general,
  enterprise,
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
        return MembershipType.clubMembers;
      case 'General':
        return MembershipType.general;
      case 'Enterprise':
        return MembershipType.enterprise;
      default:
        return null;
    }
  }
}