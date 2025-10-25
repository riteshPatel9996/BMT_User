import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import '../../../core/utility/app_utiles.dart';

class MultipleServiceBookingModel {
  final List<ServiceItem> serviceItems;
  final String? note;
  final String? name;
  final String? phone;
  final int? addressId;
  final DateTime? scheduleSlot;
  // final int? assignedTaskman;
  final BreakDownPrice pricingBreakdown;
  final int? questionOptionId;
  final List<dynamic>? addons;
  final int? packageBookingId;
  final int? packageId;
  final bool payNow; // Add pay_now field
  final bool useWallet; // Add use_wallet field
  final String? couponCode; // Add coupon_code field
  final bool addMembership; // Add add_membership field

  MultipleServiceBookingModel({
    required this.serviceItems,
    this.note,
    this.name,
    this.phone,
    this.addressId,
    this.scheduleSlot,
    // this.assignedTaskman,
    required this.pricingBreakdown,
    this.questionOptionId,
    this.addons,
    this.packageBookingId,
    this.packageId,
    this.payNow = true, // Default to Pay Now
    this.useWallet = false, // Default to not using wallet
    this.couponCode, // Add coupon_code parameter
    this.addMembership = false, // Default to not adding membership
  });

  Map<String, dynamic> toJson() {
    final json = {
      "service_items": serviceItems.map((e) => e.toJson()).toList(),
      "note": note,
      "name": name,
      "phone": phone,
      "address_id": addressId,
      "schedule_slot": AppUtils.formatScheduleSlot(scheduleSlot),
      // "assigned_taskman": assignedTaskman,
      "breakdown": pricingBreakdown.toJson(),
      "question_option_id": questionOptionId,
      "addons": addons ?? [],
      "package_booking_id": packageBookingId,
      "package_id": packageId,
      "pay_now": payNow, // Include pay_now in API request
      "use_wallet": useWallet, // Include use_wallet in API request
      "add_membership": addMembership, // Include add_membership in API request
    };
    
    // Only include coupon_code if it's not null and not empty
    if (couponCode != null && couponCode!.isNotEmpty) {
      json["coupon_code"] = couponCode;
    }
    
    return json;
  }
}

class ServiceItem {
  final int serviceId;
  final int? questionOptionId;

  ServiceItem({
    required this.serviceId,
    this.questionOptionId,
  });

  Map<String, dynamic> toJson() {
    return {
      "service_id": serviceId,
      "question_option_id": questionOptionId,
    };
  }
}
