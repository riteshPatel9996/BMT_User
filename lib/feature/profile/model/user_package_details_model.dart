import 'dart:convert';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';

import '../../profile/model/rating_model.dart';

class PackageBookingDetailsResponse {
  final PackageBookingDetails? packageBooking;
  final Package? package;
  final DateTime? expiryOn;
  final ServingCategory? category;
  final List<dynamic>? userRating;
  final BreakDownPrice? pricingBreakdown;
  final String? message; // For error responses

  PackageBookingDetailsResponse({
    this.packageBooking,
    this.package,
    this.expiryOn,
    this.category,
    this.userRating,
    this.pricingBreakdown,
    this.message,
  });

  factory PackageBookingDetailsResponse.fromRawJson(String str) =>
      PackageBookingDetailsResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PackageBookingDetailsResponse.fromJson(Map<String, dynamic> json) => PackageBookingDetailsResponse(
    packageBooking: json["package_booking"] == null
        ? null
        : PackageBookingDetails.fromJson(json["package_booking"]),
    package: json["package"] == null
        ? null
        : Package.fromJson(json["package"]),
    expiryOn: json["expiry_on"] == null
        ? null
        : DateTime.parse(json["expiry_on"]),
    category: json["category"] == null
        ? null
        : ServingCategory.fromJson(json["category"]),
    userRating: json["user_rating"],
    pricingBreakdown: json["pricing_breakdown"] == null
        ? null
        : BreakDownPrice.fromJson(json["pricing_breakdown"]),
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "package_booking": packageBooking?.toJson(),
    "package": package?.toJson(),
    "expiry_on": expiryOn?.toIso8601String(),
    "category": category?.toJson(),
    "user_rating": userRating,
    "pricing_breakdown": pricingBreakdown?.toJson(),
    "message": message,
  };
}

class PackageBookingDetails {
  final int? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? userId;
  final int? packageId;
  final int? primaryTotal;
  final int? primaryUsed;
  final String? primaryUnit;
  final int? secondaryTotal;
  final int? secondaryUsed;
  final String? secondaryUnit;
  final bool? isActive;
  final int? selectedServiceOptionId;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? status;
  final double? intendedWalletDeduction;
  final int? categoryId;
  final int? planId;

  PackageBookingDetails({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.packageId,
    this.primaryTotal,
    this.primaryUsed,
    this.primaryUnit,
    this.secondaryTotal,
    this.secondaryUsed,
    this.secondaryUnit,
    this.isActive,
    this.selectedServiceOptionId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.status,
    this.intendedWalletDeduction,
    this.categoryId,
    this.planId,
  });

  factory PackageBookingDetails.fromRawJson(String str) =>
      PackageBookingDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PackageBookingDetails.fromJson(Map<String, dynamic> json) => PackageBookingDetails(
    id: json["id"],
    createdAt: json["created_at"] == null
        ? null
        : DateTime.parse(json["created_at"]),
    updatedAt: json["updated_at"] == null
        ? null
        : DateTime.parse(json["updated_at"]),
    userId: json["user_id"],
    packageId: json["package_id"],
    primaryTotal: json["primary_total"],
    primaryUsed: json["primary_used"],
    primaryUnit: json["primary_unit"],
    secondaryTotal: json["secondary_total"],
    secondaryUsed: json["secondary_used"],
    secondaryUnit: json["secondary_unit"],
    isActive: json["is_active"],
    selectedServiceOptionId: json["selected_service_option_id"],
    razorpayOrderId: json["razorpay_order_id"],
    razorpayPaymentId: json["razorpay_payment_id"],
    status: json["status"],
    intendedWalletDeduction: json["intended_wallet_deduction"]?.toDouble(),
    categoryId: json["category_id"],
    planId: json["plan_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
    "user_id": userId,
    "package_id": packageId,
    "primary_total": primaryTotal,
    "primary_used": primaryUsed,
    "primary_unit": primaryUnit,
    "secondary_total": secondaryTotal,
    "secondary_used": secondaryUsed,
    "secondary_unit": secondaryUnit,
    "is_active": isActive,
    "selected_service_option_id": selectedServiceOptionId,
    "razorpay_order_id": razorpayOrderId,
    "razorpay_payment_id": razorpayPaymentId,
    "status": status,
    "intended_wallet_deduction": intendedWalletDeduction,
    "category_id": categoryId,
    "plan_id": planId,
  };
}

class Package {
  final int? id;
  final String? name;
  final String? description;
  final String? packageType;
  final List<ServingCategory>? servingCategories;

  Package({
    this.id,
    this.name,
    this.description,
    this.packageType,
    this.servingCategories,
  });

  factory Package.fromRawJson(String str) => Package.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Package.fromJson(Map<String, dynamic> json) => Package(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    packageType: json["package_type"],
    servingCategories: json["serving_categories"] == null
        ? []
        : List<ServingCategory>.from(json["serving_categories"].map((x) => ServingCategory.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "package_type": packageType,
    "serving_categories": servingCategories == null
        ? []
        : List<dynamic>.from(servingCategories!.map((x) => x.toJson())),
  };
}

class ServingCategory {
  final int? id;
  final String? name;
  final String? description;

  ServingCategory({
    this.id,
    this.name,
    this.description,
  });

  factory ServingCategory.fromRawJson(String str) =>
      ServingCategory.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServingCategory.fromJson(Map<String, dynamic> json) => ServingCategory(
    id: json["id"],
    name: json["name"],
    description: json["description"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
  };
}