import 'dart:convert';
import 'package:bookmytask/feature/profile/model/rating_model.dart';

// Main model for the booking response
class UserServiceBooking {
  final int? id;
  final String? name;
  final String? note;
  final String? phone;
  final String? status;
  final RatingModel? ratings;
  final String? userId;
  final List<ServiceDetail>? services;
  final int? addressId;
  final List<CategoryDetail>? categories;
  final DateTime? createdAt;
  final int? packageId;
  final int? serviceId;
  final DateTime? updatedAt;
  final int? categoryId;
  final bool? softDelete;
  final DateTime? scheduleSlot;
  final String? paymentStatus;
  final int? assignedTaskman;
  final PricingBreakdown? pricingBreakdown;
  final String? razorpayOrderId;
  final int? packageBookingId;
  final int? questionOptionId;
  final String? razorpayPaymentId;
  final double? totalHoursRequired;
  final double? additionalHoursRequired;
  final double? intendedWalletDeduction;

  UserServiceBooking({
    this.id,
    this.name,
    this.note,
    this.phone,
    this.status,
    this.ratings,
    this.userId,
    this.services,
    this.addressId,
    this.categories,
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

  UserServiceBooking copyWith({
    int? id,
    String? name,
    String? note,
    String? phone,
    String? status,
    RatingModel? ratings,
    String? userId,
    List<ServiceDetail>? services,
    int? addressId,
    List<CategoryDetail>? categories,
    DateTime? createdAt,
    int? packageId,
    int? serviceId,
    DateTime? updatedAt,
    int? categoryId,
    bool? softDelete,
    DateTime? scheduleSlot,
    String? paymentStatus,
    int? assignedTaskman,
    PricingBreakdown? pricingBreakdown,
    String? razorpayOrderId,
    int? packageBookingId,
    int? questionOptionId,
    String? razorpayPaymentId,
    double? totalHoursRequired,
    double? additionalHoursRequired,
    double? intendedWalletDeduction,
  }) =>
      UserServiceBooking(
        id: id ?? this.id,
        name: name ?? this.name,
        note: note ?? this.note,
        phone: phone ?? this.phone,
        status: status ?? this.status,
        ratings: ratings ?? this.ratings,
        userId: userId ?? this.userId,
        services: services ?? this.services,
        addressId: addressId ?? this.addressId,
        categories: categories ?? this.categories,
        createdAt: createdAt ?? this.createdAt,
        packageId: packageId ?? this.packageId,
        serviceId: serviceId ?? this.serviceId,
        updatedAt: updatedAt ?? this.updatedAt,
        categoryId: categoryId ?? this.categoryId,
        softDelete: softDelete ?? this.softDelete,
        scheduleSlot: scheduleSlot ?? this.scheduleSlot,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        assignedTaskman: assignedTaskman ?? this.assignedTaskman,
        pricingBreakdown: pricingBreakdown ?? this.pricingBreakdown,
        razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
        packageBookingId: packageBookingId ?? this.packageBookingId,
        questionOptionId: questionOptionId ?? this.questionOptionId,
        razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
        totalHoursRequired: totalHoursRequired ?? this.totalHoursRequired,
        additionalHoursRequired: additionalHoursRequired ?? this.additionalHoursRequired,
        intendedWalletDeduction: intendedWalletDeduction ?? this.intendedWalletDeduction,
      );

  factory UserServiceBooking.fromRawJson(String str) =>
      UserServiceBooking.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserServiceBooking.fromJson(Map<String, dynamic> json) => UserServiceBooking(
    id: json["id"],
    name: json["name"],
    note: json["note"],
    phone: json["phone"],
    status: json["status"],
    ratings: json["ratings"] == null ? null : RatingModel.fromJson(json["ratings"]),
    userId: json["user_id"],
    services: json["services"] == null
        ? []
        : List<ServiceDetail>.from(json["services"]!.map((x) => ServiceDetail.fromJson(x))),
    addressId: json["address_id"],
    categories: json["categories"] == null
        ? []
        : List<CategoryDetail>.from(json["categories"]!.map((x) => CategoryDetail.fromJson(x))),
    createdAt: json["created_at"] == null ? null : DateTime.parse(json["created_at"]),
    packageId: json["package_id"],
    serviceId: json["service_id"],
    updatedAt: json["updated_at"] == null ? null : DateTime.parse(json["updated_at"]),
    categoryId: json["category_id"],
    softDelete: json["soft_delete"],
    scheduleSlot: json["schedule_slot"] == null ? null : DateTime.parse(json["schedule_slot"]),
    paymentStatus: json["payment_status"],
    assignedTaskman: json["assigned_taskman"],
    pricingBreakdown: json["pricing_breakdown"] == null
        ? null
        : PricingBreakdown.fromJson(json["pricing_breakdown"]),
    razorpayOrderId: json["razorpay_order_id"],
    packageBookingId: json["package_booking_id"],
    questionOptionId: json["question_option_id"],
    razorpayPaymentId: json["razorpay_payment_id"],
    totalHoursRequired: (json["total_hours_required"] as num?)?.toDouble(),
    additionalHoursRequired: (json["additional_hours_required"] as num?)?.toDouble(),
    intendedWalletDeduction: (json["intended_wallet_deduction"] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "note": note,
    "phone": phone,
    "status": status,
    "ratings": ratings?.toJson(),
    "user_id": userId,
    "services": services == null ? [] : List<dynamic>.from(services!.map((x) => x.toJson())),
    "address_id": addressId,
    "categories": categories == null ? [] : List<dynamic>.from(categories!.map((x) => x.toJson())),
    "created_at": createdAt?.toIso8601String(),
    "package_id": packageId,
    "service_id": serviceId,
    "updated_at": updatedAt?.toIso8601String(),
    "category_id": categoryId,
    "soft_delete": softDelete,
    "schedule_slot": scheduleSlot?.toIso8601String(),
    "payment_status": paymentStatus,
    "assigned_taskman": assignedTaskman,
    "pricing_breakdown": pricingBreakdown?.toJson(),
    "razorpay_order_id": razorpayOrderId,
    "package_booking_id": packageBookingId,
    "question_option_id": questionOptionId,
    "razorpay_payment_id": razorpayPaymentId,
    "total_hours_required": totalHoursRequired,
    "additional_hours_required": additionalHoursRequired,
    "intended_wallet_deduction": intendedWalletDeduction,
  };
}

// Service detail model
class ServiceDetail {
  final int? id;
  final String? name;
  final double? avgDuration;

  ServiceDetail({
    this.id,
    this.name,
    this.avgDuration,
  });

  ServiceDetail copyWith({
    int? id,
    String? name,
    double? avgDuration,
  }) =>
      ServiceDetail(
        id: id ?? this.id,
        name: name ?? this.name,
        avgDuration: avgDuration ?? this.avgDuration,
      );

  factory ServiceDetail.fromRawJson(String str) => ServiceDetail.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceDetail.fromJson(Map<String, dynamic> json) => ServiceDetail(
    id: (json["id"] as num?)?.toInt(),
    name: json["name"],
    avgDuration: (json["avg_duration"] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "avg_duration": avgDuration,
  };
}

// Category detail model
class CategoryDetail {
  final int? id;
  final String? name;
  final int? serviceId;

  CategoryDetail({
    this.id,
    this.name,
    this.serviceId,
  });

  CategoryDetail copyWith({
    int? id,
    String? name,
    int? serviceId,
  }) =>
      CategoryDetail(
        id: id ?? this.id,
        name: name ?? this.name,
        serviceId: serviceId ?? this.serviceId,
      );

  factory CategoryDetail.fromRawJson(String str) => CategoryDetail.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CategoryDetail.fromJson(Map<String, dynamic> json) => CategoryDetail(
    id: (json["id"] as num?)?.toInt(),
    name: json["name"],
    serviceId: (json["service_id"] as num?)?.toInt(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "service_id": serviceId,
  };
}

// Pricing breakdown model (simplified version specific to booking response)
class PricingBreakdown {
  final double? subtotal;
  final double? taxes;
  final double? discounts;
  final double? discountTotal;
  final double? final_;
  final double? total;
  final double? totalMembershipDiscountAvailed;
  final double? totalNonMembershipDiscountAvailed;
  final double? totalHappyHourDiscountAvailed;
  final double? walletDeduction;

  PricingBreakdown({
    this.subtotal,
    this.taxes,
    this.discounts,
    this.discountTotal,
    this.final_,
    this.total,
    this.totalMembershipDiscountAvailed,
    this.totalNonMembershipDiscountAvailed,
    this.totalHappyHourDiscountAvailed,
    this.walletDeduction,
  });

  PricingBreakdown copyWith({
    double? subtotal,
    double? taxes,
    double? discounts,
    double? discountTotal,
    double? final_,
    double? total,
    double? totalMembershipDiscountAvailed,
    double? totalNonMembershipDiscountAvailed,
    double? totalHappyHourDiscountAvailed,
    double? walletDeduction,
  }) =>
      PricingBreakdown(
        subtotal: subtotal ?? this.subtotal,
        taxes: taxes ?? this.taxes,
        discounts: discounts ?? this.discounts,
        discountTotal: discountTotal ?? this.discountTotal,
        final_: final_ ?? this.final_,
        total: total ?? this.total,
        totalMembershipDiscountAvailed: totalMembershipDiscountAvailed ?? this.totalMembershipDiscountAvailed,
        totalNonMembershipDiscountAvailed: totalNonMembershipDiscountAvailed ?? this.totalNonMembershipDiscountAvailed,
        totalHappyHourDiscountAvailed: totalHappyHourDiscountAvailed ?? this.totalHappyHourDiscountAvailed,
        walletDeduction: walletDeduction ?? this.walletDeduction,
      );

  factory PricingBreakdown.fromRawJson(String str) => PricingBreakdown.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PricingBreakdown.fromJson(Map<String, dynamic> json) => PricingBreakdown(
    subtotal: (json["subtotal"] as num?)?.toDouble(),
    taxes: (json["taxes"] as num?)?.toDouble(),
    discounts: (json["discounts"] as num?)?.toDouble(),
    discountTotal: (json["discount_total"] as num?)?.toDouble(),
    final_: (json["final"] as num?)?.toDouble(),
    total: (json["total"] as num?)?.toDouble(),
    totalMembershipDiscountAvailed: (json["total_membership_discount_availed"] as num?)?.toDouble(),
    totalNonMembershipDiscountAvailed: (json["total_non_membership_discount_availed"] as num?)?.toDouble(),
    totalHappyHourDiscountAvailed: (json["total_happy_hour_discount_availed"] as num?)?.toDouble(),
    walletDeduction: (json["wallet_deduction"] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "subtotal": subtotal,
    "taxes": taxes,
    "discounts": discounts,
    "discount_total": discountTotal,
    "final": final_,
    "total": total,
    "total_membership_discount_availed": totalMembershipDiscountAvailed,
    "total_non_membership_discount_availed": totalNonMembershipDiscountAvailed,
    "total_happy_hour_discount_availed": totalHappyHourDiscountAvailed,
    "wallet_deduction": walletDeduction,
  };
}

