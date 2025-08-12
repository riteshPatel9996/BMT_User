import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';

class MultipleServiceBookingModel {
  final List<ServiceItem> serviceItems;
  final String? note;
  final String? name;
  final String? phone;
  final int? addressId;
  final DateTime? scheduleSlot;
  final int? assignedTaskman;
  final BreakDownPrice pricingBreakdown;
  final int? questionOptionId;
  final List<dynamic>? addons;
  final int? packageBookingId;
  final int? packageId;
  final bool payNow; // Add pay_now field

  MultipleServiceBookingModel({
    required this.serviceItems,
    this.note,
    this.name,
    this.phone,
    this.addressId,
    this.scheduleSlot,
    this.assignedTaskman,
    required this.pricingBreakdown,
    this.questionOptionId,
    this.addons,
    this.packageBookingId,
    this.packageId,
    this.payNow = true, // Default to Pay Now
  });

  Map<String, dynamic> toJson() {
    return {
      "service_items": serviceItems.map((e) => e.toJson()).toList(),
      "note": note,
      "name": name,
      "phone": phone,
      "address_id": addressId,
      "schedule_slot": scheduleSlot?.toUtc().toIso8601String(),
      "assigned_taskman": assignedTaskman,
      "breakdown": pricingBreakdown.toJson(),
      "question_option_id": questionOptionId,
      "addons": addons ?? [],
      "package_booking_id": packageBookingId,
      "package_id": packageId,
      "pay_now": payNow, // Include pay_now in API request
    };
  }
}

class ServiceItem {
  final int serviceId;
  final int questionOptionId;

  ServiceItem({
    required this.serviceId,
    required this.questionOptionId,
  });

  Map<String, dynamic> toJson() {
    return {
      "service_id": serviceId,
      "question_option_id": questionOptionId,
    };
  }
}
