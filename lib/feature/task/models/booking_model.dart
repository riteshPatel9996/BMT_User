import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';

class BookingModel {
  final int? questionOptionId;
  final int? serviceId;
  final DateTime? updatedAt;
  final bool? softDelete;
  final int? id;
  final int? addressId;
  final DateTime? scheduleSlot;
  final double? subTotal;
  final double? tax;
  final double? membershipDiscount;
  final double? walletDeduction;
  final DateTime? createdAt;
  final String? note;
  final String? name;
  final String? phone;
  ServiceModel? service;
  AddressModel? address;


  BookingModel({
    this.questionOptionId,
    this.serviceId,
    this.updatedAt,
    this.softDelete,
    this.id,
    this.addressId,
    this.scheduleSlot,
    this.subTotal,
    this.tax,
    this.membershipDiscount,
    this.walletDeduction,
    this.createdAt,
    this.note,
    this.name,
    this.phone,
    this.service,
    this.address,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      questionOptionId: json['question_option_id'],
      serviceId: json['service_id'],
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      softDelete: json['soft_delete'],
      id: json['id'],
      addressId: json['address_id'],
      scheduleSlot: json['schedule_slot'] != null
          ? DateTime.parse(json['schedule_slot'])
          : null,
      subTotal: json['sub_total'] != null
          ? double.parse(json['sub_total'].toString())
          : null,
      tax: json['tax'] != null ? double.parse(json['tax'].toString()) : null,
      membershipDiscount: json['membership_discount'] != null
          ? double.parse(json['membership_discount'].toString())
          : null,
      walletDeduction: json['wallet_deduction'] != null
          ? double.parse(json['wallet_deduction'].toString())
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      note: json['note'],
      name: json['name'],
      phone: json['phone'],
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'] as Map<String, dynamic>)
          : null,
      address: json['address'] != null
          ? AddressModel.fromMap(json['address'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    String? formattedDateTime;
    if (scheduleSlot != null) {
      final dt = scheduleSlot!.toUtc();
      formattedDateTime = "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} "
                          "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}.${dt.microsecond.toString().padLeft(6, '0')}+00";
    }
    
    return {
      'question_option_id': questionOptionId,
      'service_id': serviceId,
      // 'created_at': createdAt?.toIso8601String(),
      // 'updated_at': updatedAt?.toIso8601String(),
      // 'soft_delete': softDelete,
      'address_id': addressId,
      'schedule_slot': formattedDateTime,
      'sub_total': subTotal,
      'tax': tax,
      'membership_discount': membershipDiscount,
      'wallet_deduction': walletDeduction,
      'note': note,
      'name': name,
      'phone': phone,
    };
  }
}
