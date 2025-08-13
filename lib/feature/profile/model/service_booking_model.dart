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
    final category = CategoryModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
    return category;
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
      ratings: (() {
        final ratingsData = json['ratings'];
        if (ratingsData != null) {
          return RatingModel.fromJson(ratingsData);
        }
        return null;
      })(),
      service: json['service'] != null
          ? ServiceModel.fromJson(json['service'])
          : null,
      userId: json['user_id'] as String?,
      category: (() {
        final categoryData = json['category'];
        if (categoryData != null) {
          return CategoryModel.fromJson(categoryData);
        }
        return null;
      })(),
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
      pricingBreakdown: (() {
        final pricingData = json['pricing_breakdown'];
        if (pricingData != null) {
          return BreakDownPrice.fromJson(pricingData);
        } else {
          return BreakDownPrice.fromJson({});
        }
      })(),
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


class MultipleServiceBookingModel {
  final int? id;
  final String? name;
  final String? note;
  final String? phone;
  final String? status;
  final RatingModel? ratings;
  final List<ServiceModel>? services; // Changed from ServiceModel? service to List<ServiceModel>? services
  final String? userId;
  final CategoryModel? category;
  final int? addressId;
  final DateTime? createdAt;
  final int? packageId;
  final int? serviceId;
  final DateTime? updatedAt;
  final int? categoryId; // Added new field
  final bool? softDelete;
  final DateTime? scheduleSlot;
  final String? paymentStatus; // Added new field
  final int? assignedTaskman;
  final BreakDownPrice? pricingBreakdown; // Made nullable since it's null in your JSON
  final String? razorpayOrderId; // Added new field
  final int? packageBookingId;
  final int? questionOptionId;
  final String? razorpayPaymentId; // Added new field
  final int? totalHoursRequired;
  final int? additionalHoursRequired;
  final double? intendedWalletDeduction; // Changed from int to double

  MultipleServiceBookingModel({
    this.id,
    this.name,
    this.note,
    this.phone,
    this.status,
    this.ratings,
    this.services,
    this.userId,
    this.category,
    this.addressId,
    this.createdAt,
    this.packageId,
    this.serviceId,
    this.updatedAt,
    this.categoryId,
    this.softDelete,
    this.scheduleSlot,
    this.paymentStatus,
    this.assignedTaskman,
    this.pricingBreakdown,
    this.razorpayOrderId,
    this.packageBookingId,
    this.questionOptionId,
    this.razorpayPaymentId,
    this.totalHoursRequired,
    this.additionalHoursRequired,
    this.intendedWalletDeduction,
  });

  factory MultipleServiceBookingModel.fromJson(Map<String, dynamic> json) {
    
    final booking = MultipleServiceBookingModel(
      id: json['id'] as int?,
      name: json['name'] as String?,
      note: json['note'] as String?,
      phone: json['phone'] as String?,
      status: json['status'] as String?,
      ratings: json['ratings'] != null
          ? RatingModel.fromJson(json['ratings'])
          : null,
      services: (() {
        final servicesData = json['services'];
        if (servicesData != null) {
          final servicesList = servicesData as List;
          final parsedServices = servicesList.map((service) {
            return ServiceModel.fromJson(service);
          }).toList();
          return parsedServices;
        }
        return null;
      })(),
      userId: json['user_id'] as String?,
      category: json['category'] != null
          ? CategoryModel.fromJson(json['category'])
          : null,
      addressId: json['address_id'] as int?,
      createdAt: json['created_at'] != null
          ? (() {
              final parsed = DateTime.tryParse(json['created_at']);
              return parsed;
            })()
          : null,
      packageId: json['package_id'] as int?,
      serviceId: json['service_id'] as int?,
      updatedAt: json['updated_at'] != null
          ? (() {
              final parsed = DateTime.tryParse(json['updated_at']);
              return parsed;
            })()
          : null,
      categoryId: json['category_id'] as int?,
      softDelete: json['soft_delete'] as bool?,
      scheduleSlot: json['schedule_slot'] != null
          ? (() {
              final parsed = DateTime.tryParse(json['schedule_slot'])?.toLocal();
              return parsed;
            })()
          : null,
      paymentStatus: json['payment_status'] as String?,
      assignedTaskman: json['assigned_taskman'] as int?,
      pricingBreakdown: json['pricing_breakdown'] != null
          ? BreakDownPrice.fromJson(json['pricing_breakdown'])
          : BreakDownPrice.fromJson({}), // Create default when null
      razorpayOrderId: json['razorpay_order_id'] as String?,
      packageBookingId: json['package_booking_id'] as int?,
      questionOptionId: json['question_option_id'] as int?,
      razorpayPaymentId: json['razorpay_payment_id'] as String?,
      totalHoursRequired: json['total_hours_required'] as int?,
      additionalHoursRequired: json['additional_hours_required'] as int?,
      intendedWalletDeduction: json['intended_wallet_deduction'] as double?,
    );
    
    return booking;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'note': note,
      'phone': phone,
      'status': status,
      if (ratings != null) 'ratings': ratings!.toJson(),
      if (services != null)
        'services': services!.map((service) => service.toJson()).toList(),
      'user_id': userId,
      if (category != null) 'category': category!.toJson(),
      'address_id': addressId,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      'package_id': packageId,
      'service_id': serviceId,
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
      'category_id': categoryId,
      'soft_delete': softDelete,
      if (scheduleSlot != null) 'schedule_slot': scheduleSlot?.toIso8601String(),
      'payment_status': paymentStatus,
      'assigned_taskman': assignedTaskman,
      'pricing_breakdown': pricingBreakdown?.toJson(), // Fixed: Use null-aware operator
      'razorpay_order_id': razorpayOrderId,
      'package_booking_id': packageBookingId,
      'question_option_id': questionOptionId,
      'razorpay_payment_id': razorpayPaymentId,
      'total_hours_required': totalHoursRequired,
      'additional_hours_required': additionalHoursRequired,
      'intended_wallet_deduction': intendedWalletDeduction,
    };
  }
}