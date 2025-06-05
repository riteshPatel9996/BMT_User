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
  ServiceModel? service;
  AddressModel? address;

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
    this.service,
    this.address,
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
          ? DateTime.tryParse(json['schedule_slot'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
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
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
      address: json['address'] != null
          ? AddressModel.fromMap(json['address'])
          : null,
    );
  }

  // return BookingModel(
  //     id: json['id'],
  //     serviceId: json['service_id'],
  //     questionOptionId: json['question_option_id'],
  //     addressId: json['address_id'],
  //     pricingBreakdown: BreakDownPrice.fromJson(json['pricing_breakdown']),
  //     softDelete: json['soft_delete'],
  //     scheduleSlot: json['schedule_slot'] != null
  //         ? DateTime.parse(json['schedule_slot'])
  //         : null,
  //     createdAt: json['created_at'] != null
  //         ? DateTime.parse(json['created_at'])
  //         : null,
  //     updatedAt: json['updated_at'] != null
  //         ? DateTime.parse(json['updated_at'])
  //         : null,
  //     note: json['note'],
  //     name: json['name'],
  //     phone: json['phone'],
  //     service: json['service'] != null
  //         ? ServiceModel.fromJson(json['service'])
  //         : null,
  //     address: json['address'] != null
  //         ? AddressModel.fromMap(json['address'])
  //         : null,
  //   );
  // }

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'question_option_id': questionOptionId,
      'address_id': addressId,
      'pricing_breakdown': pricingBreakdown.toJson(),
      'soft_delete': softDelete,
      'schedule_slot': scheduleSlot?.toIso8601String(),
      'note': note,
      'name': name,
      'phone': phone,
      'status': status,
      'assigned_taskman': assignedTaskman,
      'addon_ids': addonIds,
      'package_booking_id': packageBookingId,
      'package_id': packageId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
