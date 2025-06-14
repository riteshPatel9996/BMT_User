import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';

import '../../task/models/service_model.dart';

class CategoryModel {
  final int? id;
  final String? name;

  CategoryModel({
    this.id,
    this.name,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class ServiceBookingModel {
  final int? id;
  final String? name;
  final String? note;
  final String? phone;
  final String? status;
  final RatingModel? ratings;
  final ServiceModel? service;
  final String? userId;
  final CategoryModel? category;
  final int? addressId;
  final DateTime? createdAt;
  final int? packageId;
  final int? serviceId;
  final DateTime? updatedAt;
  final bool? softDelete;
  final DateTime? scheduleSlot;
  final int? assignedTaskman;
  final BreakDownPrice pricingBreakdown;
  final int? packageBookingId;
  final int? questionOptionId;
  final int? totalHoursRequired;
  final int? additionalHoursRequired;

  ServiceBookingModel({
    this.id,
    this.name,
    this.note,
    this.phone,
    this.status,
    this.ratings,
    this.service,
    this.userId,
    this.category,
    this.addressId,
    this.createdAt,
    this.packageId,
    this.serviceId,
    this.updatedAt,
    this.softDelete,
    this.scheduleSlot,
    this.assignedTaskman,
    required this.pricingBreakdown,
    this.packageBookingId,
    this.questionOptionId,
    this.totalHoursRequired,
    this.additionalHoursRequired,
  });

  factory ServiceBookingModel.fromJson(Map<String, dynamic> json) {
    return ServiceBookingModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      note: json['note'] as String?,
      phone: json['phone'] as String?,
      status: json['status'] as String?,
      ratings: json['ratings'] != null
          ? RatingModel.fromJson(json['ratings'])
          : null,
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
      userId: json['user_id'] as String?,
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
      addressId: json['address_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      packageId: json['package_id'] as int?,
      serviceId: json['service_id'] as int?,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
      softDelete: json['soft_delete'] as bool?,
      scheduleSlot: json['schedule_slot'] != null
          ? DateTime.tryParse(json['schedule_slot'])?.toLocal()
          : null,
      assignedTaskman: json['assigned_taskman'] as int?,
      pricingBreakdown: json['pricing_breakdown'] != null
          ? BreakDownPrice.fromJson(json['pricing_breakdown'])
          : BreakDownPrice.fromJson({}),
      packageBookingId: json['package_booking_id'] as int?,
      questionOptionId: json['question_option_id'] as int?,
      totalHoursRequired: json['total_hours_required'] as int?,
      additionalHoursRequired: json['additional_hours_required'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'note': note,
      'phone': phone,
      'status': status,
      if (ratings != null) 'ratings': ratings!.toJson(),
      if (service != null) 'service': service!.toJson(),
      'user_id': userId,
      if (category != null) 'category': category!.toJson(),
      'address_id': addressId,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      'package_id': packageId,
      'service_id': serviceId,
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      if (scheduleSlot != null) 'schedule_slot': scheduleSlot?.toIso8601String(),
      'assigned_taskman': assignedTaskman,
      'pricing_breakdown': pricingBreakdown.toJson(),
      'package_booking_id': packageBookingId,
      'question_option_id': questionOptionId,
      'total_hours_required': totalHoursRequired,
      'additional_hours_required': additionalHoursRequired,
    };
  }
}

// Usage example for parsing the JSON array:
class ServiceBookingResponse {
  static List<ServiceBookingModel> fromJsonArray(List<dynamic> jsonArray) {
    return jsonArray.map((json) {
      // Extract the nested booking data
      final bookingData = json['get_user_service_bookings'];
      return ServiceBookingModel.fromJson(bookingData);
    }).toList();
  }

  // Direct parsing if the response is already a single booking object
  static ServiceBookingModel fromSingleJson(Map<String, dynamic> json) {
    return ServiceBookingModel.fromJson(json);
  }
}