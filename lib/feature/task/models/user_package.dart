import 'dart:convert';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/models/razorpay_order_model.dart';

import '../../profile/model/rating_model.dart';

class UserPackage {
  final int? id;
  final DateTime? createdAt;
  final DateTime? expiryAt;
  final DateTime? updatedAt;
  final int? packageId;
  final int? primaryTotal;
  final int? primaryUsed;
  final String? primaryUnit;
  final int? secondaryTotal;
  final int? secondaryUsed;
  final String? secondaryUnit;
  final int? selectedServiceOptionId;
  final BreakDownPrice? pricingBreakdown;
  final PackageUsages? packageUsages;
  final Package? package;
  final RatingModel? ratings;
  final RazorpayOrderModel? razorpayOrder;
  final String? userId;
  final String? status;
  final String? razorpayPaymentId;
  final bool? isActive;
  final double? intendedWalletDeduction;
  final int? categoryId;
  final int? planId;
  final dynamic userRating;
  final String? razorpayOrderId;
  final ServingCategory? category;

  UserPackage({
    this.id,
    this.createdAt,
    this.updatedAt,
    this.expiryAt,
    this.packageId,
    this.primaryTotal,
    this.primaryUsed,
    this.primaryUnit,
    this.secondaryTotal,
    this.secondaryUsed,
    this.secondaryUnit,
    this.selectedServiceOptionId,
    this.pricingBreakdown,
    this.packageUsages,
    this.package,
    this.ratings,
    this.razorpayOrder,
    this.userId,
    this.status,
    this.razorpayPaymentId,
    this.isActive,
    this.intendedWalletDeduction,
    this.categoryId,
    this.planId,
    this.userRating,
    this.razorpayOrderId,
    this.category,
  });

  factory UserPackage.fromRawJson(String str) =>
      UserPackage.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserPackage.fromJson(Map<String, dynamic> json) => UserPackage(
        id: json["id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        expiryAt: json["expiry_on"] == null
            ? null
            : DateTime.parse(json["expiry_on"]),
        packageId: json["package_id"],
        primaryTotal: json["primary_total"],
        primaryUsed: json["primary_used"],
        primaryUnit: json["primary_unit"],
        secondaryTotal: json["secondary_total"],
        secondaryUsed: json["secondary_used"],
        secondaryUnit: json["secondary_unit"],
        selectedServiceOptionId: json["selected_service_option_id"],
        pricingBreakdown: json["pricing_breakdown"] == null
            ? null
            : BreakDownPrice.fromJson(json["pricing_breakdown"]),
        packageUsages: json["package_usages"] == null
            ? null
            : PackageUsages.fromJson(json["package_usages"]),
        package:
            json["package"] == null ? null : Package.fromJson(json["package"]),
        ratings: json["ratings"] == null
            ? null
            : RatingModel.fromJson(json["ratings"]),
        razorpayOrder: json["razorpay_order"] == null
            ? null
            : RazorpayOrderModel.fromJson(json["razorpay_order"]),
        userId: json["user_id"],
        status: json["status"],
        razorpayPaymentId: json["razorpay_payment_id"],
        isActive: json["is_active"],
        intendedWalletDeduction: json["intended_wallet_deduction"]?.toDouble(),
        categoryId: json["category_id"],
        planId: json["plan_id"],
        userRating: json["user_rating"],
        razorpayOrderId: json["razorpay_order_id"],
        category: json["category"] == null
            ? null
            : ServingCategory.fromJson(json["category"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
        "expiry_on": expiryAt?.toIso8601String(),
        "package_id": packageId,
        "primary_total": primaryTotal,
        "primary_used": primaryUsed,
        "primary_unit": primaryUnit,
        "secondary_total": secondaryTotal,
        "secondary_used": secondaryUsed,
        "secondary_unit": secondaryUnit,
        "selected_service_option_id": selectedServiceOptionId,
        "pricing_breakdown": pricingBreakdown?.toJson(),
        "package_usages": packageUsages?.toJson(),
        "package": package?.toJson(),
        "ratings": ratings?.toJson(),
        "razorpay_order": razorpayOrder?.toJson(),
        "user_id": userId,
        "status": status,
        "razorpay_payment_id": razorpayPaymentId,
        "is_active": isActive,
        "intended_wallet_deduction": intendedWalletDeduction,
        "category_id": categoryId,
        "plan_id": planId,
        "user_rating": userRating,
        "razorpay_order_id": razorpayOrderId,
        "category": category?.toJson(),
      };
}

class PackageUsages {
  final int? maxUsagePerDuration;
  final String? durationUnit;

  PackageUsages({
    this.maxUsagePerDuration,
    this.durationUnit,
  });

  factory PackageUsages.fromRawJson(String str) =>
      PackageUsages.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PackageUsages.fromJson(Map<String, dynamic> json) => PackageUsages(
        maxUsagePerDuration: json["max_usage_per_duration"],
        durationUnit: json["duration_unit"],
      );

  Map<String, dynamic> toJson() => {
        "max_usage_per_duration": maxUsagePerDuration,
        "duration_unit": durationUnit,
      };
}

class ServingCategory {
  final int? id;
  final String? name;
  final String? description;
  final String? iconSvg; // Missing field added

  ServingCategory({
    this.id,
    this.name,
    this.description,
    this.iconSvg,
  });

  factory ServingCategory.fromRawJson(String str) =>
      ServingCategory.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServingCategory.fromJson(Map<String, dynamic> json) => ServingCategory(
    id: json["id"],
    name: json["name"],
    description: json["description"],
    iconSvg: json["icon_svg"], // Added mapping
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "icon_svg": iconSvg, // Added to JSON output
  };
}

class Package {
  final int? id;
  final String? name;
  final String? description;
  final String? packageType;
  final int? serviceId;
  final int? startingPrice;
  final int? averageServiceDuration;
  final List<int>? categoryIds;
  final List<String>? categoryNames;
  final List<ServingCategory>? servingCategories;

  Package({
    this.id,
    this.name,
    this.description,
    this.packageType,
    this.serviceId,
    this.startingPrice,
    this.averageServiceDuration,
    this.categoryIds,
    this.categoryNames,
    this.servingCategories,
  });

  factory Package.fromRawJson(String str) => Package.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Package.fromJson(Map<String, dynamic> json) => Package(
        id: json["id"],
        name: json["name"],
        description: json["description"],
        packageType: json["package_type"],
        serviceId: json["service_id"],
        startingPrice: json["starting_price"],
        averageServiceDuration: json["average_service_duration"],
        categoryIds: json["category_ids"] == null
            ? []
            : List<int>.from(json["category_ids"]),
        categoryNames: json["category_names"] == null
            ? []
            : List<String>.from(json["category_names"]),
        servingCategories: json["serving_categories"] == null
            ? []
            : List<ServingCategory>.from(json["serving_categories"].map((x) => ServingCategory.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "package_type": packageType,
        "service_id": serviceId,
        "starting_price": startingPrice,
        "average_service_duration": averageServiceDuration,
        "category_ids": categoryIds == null
            ? []
            : List<dynamic>.from(categoryIds!.map((x) => x)),
        "category_names": categoryNames == null
            ? []
            : List<dynamic>.from(categoryNames!.map((x) => x)),
        "serving_categories": servingCategories == null
            ? []
            : List<dynamic>.from(servingCategories!.map((x) => x.toJson())),
      };
}
