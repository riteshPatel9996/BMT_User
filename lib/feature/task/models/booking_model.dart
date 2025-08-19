import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/task/models/razorpay_order_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import '../../user/model/address_model.dart';

class BookingModel {
  final int? id;
  final int? serviceId;
  final int? questionOptionId;
  final int? addressId;
  final BreakDownPrice pricingBreakdown;
  final bool? softDelete;
  final DateTime? scheduleSlot;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? note;
  final String? name;
  final String? phone;
  final String? status;
  final int? assignedTaskman;
  final List<int>? addonIds;
  final int? packageBookingId;
  final int? packageId;
  final int? categoryId;
  ServiceModel? service;
  AddressModel? address;
  final RazorpayOrderModel? razorpayOrder;

  BookingModel({
    this.id,
    this.serviceId,
    this.questionOptionId,
    this.addressId,
    required this.pricingBreakdown,
    this.softDelete,
    this.scheduleSlot,
    this.createdAt,
    this.updatedAt,
    this.note,
    this.name,
    this.phone,
    this.status,
    this.assignedTaskman,
    this.addonIds,
    this.packageBookingId,
    this.packageId,
    this.categoryId,
    this.service,
    this.address,
    this.razorpayOrder
  });


  factory BookingModel.fromJson(Map<String, dynamic> json) {

    return BookingModel(
      id: json['id'] as int?,
      serviceId: json['service_id'] as int?,
      questionOptionId: json['question_option_id'] as int?,
      addressId: json['address_id'] as int?,
      pricingBreakdown: json['pricing_breakdown'] != null
          ? BreakDownPrice.fromJson(json['pricing_breakdown'])
          : BreakDownPrice.fromJson({}),
      softDelete: json['soft_delete'] as bool?,
      scheduleSlot: json['schedule_slot'] != null
          ? DateTime.tryParse(json['schedule_slot'])?.toLocal()
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
      note: json['note'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      status: json['status'] as String?,
      assignedTaskman: json['assigned_taskman'] as int?,
      addonIds: json['addon_ids'] != null
          ? List<int>.from(json['addon_ids'])
          : null,
      packageBookingId: json['package_booking_id'] as int?,
      packageId: json['package_id'] as int?,
      categoryId: json['category_id'] as int?,
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
      address: json['address'] != null
          ? AddressModel.fromMap(json['address'])
          : null,
      razorpayOrder: json['razorpay_order'] != null
          ? RazorpayOrderModel.fromJson(json['razorpay_order'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'question_option_id': questionOptionId,
      'address_id': addressId,
      'pricing_breakdown': pricingBreakdown.toJson(),
      'soft_delete': softDelete,
      'schedule_slot': AppUtils.formatScheduleDateTime(scheduleSlot!),
      'note': note,
      'name': name,
      'phone': phone,
      'status': status,
      'assigned_taskman': assignedTaskman,
      'addon_ids': addonIds,
      'package_booking_id': packageBookingId,
      'package_id': packageId,
      'category_id': categoryId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt?.toUtc().toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }
}
