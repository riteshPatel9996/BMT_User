import 'dart:convert';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/profile/model/taskman_details.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import '../../task/models/service_price_breakdown.dart';

// Main Booking Details Model
class BookingDetailsModel {
  final int? id;
  final String? name;
  final String? note;
  final String? phone;
  final String? status;
  final BookingAddress? address;
  final RatingModel? ratings;
  final List<Taskman>? taskman;
  final List<AddonDetails>? addons;
  final String? userId;
  final List<ServiceDetails>? services;
  final int? addressId;
  final List<CategoryDetails>? categories;
  final String? createdAt;
  final int? packageId;
  final int? serviceId;
  final String? updatedAt;
  final int? categoryId;
  final bool? softDelete;
  final String? scheduleSlot;
  final String? paymentStatus;
  final int? assignedTaskman;
  final BreakDownPrice? pricingBreakdown;
  final String? razorpayOrderId;
  final int? packageBookingId;
  final int? questionOptionId;
  final String? razorpayPaymentId;
  final bool? membershipPurchased;
  final int? totalHoursRequired;
  final int? additionalHoursRequired;
  final double? intendedWalletDeduction;

  BookingDetailsModel({
    this.id,
    this.name,
    this.note,
    this.phone,
    this.status,
    this.address,
    this.ratings,
    this.taskman,
    this.userId,
    this.services,
    this.addressId,
    this.categories,
    this.createdAt,
    this.packageId,
    this.serviceId,
    this.updatedAt,
    this.categoryId,
    this.addons,
    this.softDelete,
    this.scheduleSlot,
    this.paymentStatus,
    this.assignedTaskman,
    this.pricingBreakdown,
    this.razorpayOrderId,
    this.packageBookingId,
    this.questionOptionId,
    this.razorpayPaymentId,
    this.membershipPurchased,
    this.totalHoursRequired,
    this.additionalHoursRequired,
    this.intendedWalletDeduction,
  });

  BookingDetailsModel copyWith({
    int? id,
    String? name,
    String? note,
    String? phone,
    String? status,
    BookingAddress? address,
    RatingModel? ratings,
    List<Taskman>? taskman,
    String? userId,
    List<ServiceDetails>? services,
    int? addressId,
    List<CategoryDetails>? categories,
    String? createdAt,
    List<AddonDetails>? addons,
    int? packageId,
    int? serviceId,
    String? updatedAt,
    int? categoryId,
    bool? softDelete,
    String? scheduleSlot,
    String? paymentStatus,
    int? assignedTaskman,
    BreakDownPrice? pricingBreakdown,
    String? razorpayOrderId,
    int? packageBookingId,
    int? questionOptionId,
    String? razorpayPaymentId,
    bool? membershipPurchased,
    int? totalHoursRequired,
    int? additionalHoursRequired,
    double? intendedWalletDeduction,
  }) =>
      BookingDetailsModel(
        id: id ?? this.id,
        name: name ?? this.name,
        note: note ?? this.note,
        phone: phone ?? this.phone,
        status: status ?? this.status,
        address: address ?? this.address,
        ratings: ratings ?? this.ratings,
        taskman: taskman ?? this.taskman,
        userId: userId ?? this.userId,
        services: services ?? this.services,
        addressId: addressId ?? this.addressId,
        categories: categories ?? this.categories,
        createdAt: createdAt ?? this.createdAt,
        packageId: packageId ?? this.packageId,
        serviceId: serviceId ?? this.serviceId,
        updatedAt: updatedAt ?? this.updatedAt,
        addons: addons ?? this.addons,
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
        membershipPurchased: membershipPurchased ?? this.membershipPurchased,
        totalHoursRequired: totalHoursRequired ?? this.totalHoursRequired,
        additionalHoursRequired:
            additionalHoursRequired ?? this.additionalHoursRequired,
        intendedWalletDeduction:
            intendedWalletDeduction ?? this.intendedWalletDeduction,
      );

  factory BookingDetailsModel.fromRawJson(String str) =>
      BookingDetailsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookingDetailsModel.fromJson(Map<String, dynamic> json) =>
      BookingDetailsModel(
        id: (json["id"] as num?)?.toInt(),
        name: json["name"],
        note: json["note"],
        phone: json["phone"],
        status: json["status"],
        address: json["address"] == null
            ? null
            : BookingAddress.fromJson(json["address"]),
        ratings: json["ratings"] == null
            ? null
            : RatingModel.fromJson(json["ratings"]),
        taskman:json["taskmen"] == null ? null : List<Taskman>.from(json["taskmen"]!.map((x) => Taskman.fromJson(x))),
        userId: json["user_id"],
        services: json["services"] == null
            ? []
            : List<ServiceDetails>.from(
                json["services"]!.map((x) => ServiceDetails.fromJson(x))),
        addressId: (json["address_id"] as num?)?.toInt(),
        categories: json["categories"] == null
            ? []
            : List<CategoryDetails>.from(
                json["categories"]!.map((x) => CategoryDetails.fromJson(x))),
        createdAt: json["created_at"],
        packageId: (json["package_id"] as num?)?.toInt(),
        serviceId: (json["service_id"] as num?)?.toInt(),
        addons: json["addons"] == null? null: List<AddonDetails>.from(json["addons"]!.map((x) => AddonDetails.fromJson(x))),
        updatedAt: json["updated_at"],
        categoryId: (json["category_id"] as num?)?.toInt(),
        softDelete: json["soft_delete"],
        scheduleSlot: json["schedule_slot"],
        paymentStatus: json["payment_status"],
        assignedTaskman: (json["assigned_taskman"] as num?)?.toInt(),
        pricingBreakdown: json["pricing_breakdown"] == null
            ? null
            : BreakDownPrice.fromJson(json["pricing_breakdown"]),
        razorpayOrderId: json["razorpay_order_id"],
        packageBookingId: (json["package_booking_id"] as num?)?.toInt(),
        questionOptionId: (json["question_option_id"] as num?)?.toInt(),
        razorpayPaymentId: json["razorpay_payment_id"],
        membershipPurchased: json["membership_purchased"],
        totalHoursRequired: (json["total_hours_required"] as num?)?.toInt(),
        additionalHoursRequired:
            (json["additional_hours_required"] as num?)?.toInt(),
        intendedWalletDeduction:
            (json["intended_wallet_deduction"] as num?)?.toDouble(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "note": note,
        "phone": phone,
        "status": status,
        "address": address?.toJson(),
        "ratings": ratings?.toJson(),
        "taskman": taskman == null
            ? []
            : List<dynamic>.from(taskman!.map((x) => x.toJson())),
        "user_id": userId,
        "services": services == null
            ? []
            : List<dynamic>.from(services!.map((x) => x.toJson())),
        "address_id": addressId,
        "categories": categories == null
            ? []
            : List<CategoryDetails>.from(categories!.map((x) => x.toJson())),
        "created_at": createdAt,
        "addons": addons == null
            ? []
            : List<dynamic>.from(addons!.map((x) => x.toJson())),
        "package_id": packageId,
        "service_id": serviceId,
        "updated_at": updatedAt,
        "category_id": categoryId,
        "soft_delete": softDelete,
        "schedule_slot": scheduleSlot,
        "payment_status": paymentStatus,
        "assigned_taskman": assignedTaskman,
        "pricing_breakdown": pricingBreakdown?.toJson(),
        "razorpay_order_id": razorpayOrderId,
        "package_booking_id": packageBookingId,
        "question_option_id": questionOptionId,
        "razorpay_payment_id": razorpayPaymentId,
        "membership_purchased": membershipPurchased,
        "total_hours_required": totalHoursRequired,
        "additional_hours_required": additionalHoursRequired,
        "intended_wallet_deduction": intendedWalletDeduction,
      };
}

// Booking Address Model
class BookingAddress {
  final int? id;
  final String? area;
  final String? name;
  final String? pincode;
  final String? userId;
  final String? createdAt;
  final String? updatedAt;
  final String? coordinates;
  final String? buildingName;
  final String? houseFlatFloor;
  final String? directionsToReach;

  BookingAddress({
    this.id,
    this.area,
    this.name,
    this.pincode,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.coordinates,
    this.buildingName,
    this.houseFlatFloor,
    this.directionsToReach,
  });

  BookingAddress copyWith({
    int? id,
    String? area,
    String? name,
    String? pincode,
    String? userId,
    String? createdAt,
    String? updatedAt,
    String? coordinates,
    String? buildingName,
    String? houseFlatFloor,
    String? directionsToReach,
  }) =>
      BookingAddress(
        id: id ?? this.id,
        area: area ?? this.area,
        name: name ?? this.name,
        pincode: pincode ?? this.pincode,
        userId: userId ?? this.userId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        coordinates: coordinates ?? this.coordinates,
        buildingName: buildingName ?? this.buildingName,
        houseFlatFloor: houseFlatFloor ?? this.houseFlatFloor,
        directionsToReach: directionsToReach ?? this.directionsToReach,
      );

  factory BookingAddress.fromRawJson(String str) =>
      BookingAddress.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BookingAddress.fromJson(Map<String, dynamic> json) => BookingAddress(
        id: (json["id"] as num?)?.toInt(),
        area: json["area"],
        name: json["name"],
        pincode: json["pincode"],
        userId: json["user_id"],
        createdAt: json["created_at"],
        updatedAt: json["updated_at"],
        coordinates: json["coordinates"],
        buildingName: json["building_name"],
        houseFlatFloor: json["house_flat_floor"],
        directionsToReach: json["directions_to_reach"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "area": area,
        "name": name,
        "pincode": pincode,
        "user_id": userId,
        "created_at": createdAt,
        "updated_at": updatedAt,
        "coordinates": coordinates,
        "building_name": buildingName,
        "house_flat_floor": houseFlatFloor,
        "directions_to_reach": directionsToReach,
      };
}

// Taskman Model

// Service Details Model
class ServiceDetails {
  final int? id;
  final String? name;
  final num? avgDuration;
  final int? amountPaid;
  ServiceDetails({
    this.id,
    this.name,
    this.avgDuration,
    this.amountPaid,
  });

  ServiceDetails copyWith({
    int? id,
    String? name,
    num? avgDuration,
    int? amountPaid,
  }) =>
      ServiceDetails(
        id: id ?? this.id,
        name: name ?? this.name,
        avgDuration: avgDuration ?? this.avgDuration,
        amountPaid: amountPaid ?? this.amountPaid,
      );

  factory ServiceDetails.fromRawJson(String str) =>
      ServiceDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ServiceDetails.fromJson(Map<String, dynamic> json) => ServiceDetails(
        id: (json["id"] as num?)?.toInt(),
        name: json["name"],
        avgDuration: json["avg_duration"] as num?,
        amountPaid: (json["amount_paid"] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "avg_duration": avgDuration,
        "amount_paid": amountPaid,
      };
}

// Category Details Model
class CategoryDetails {
  final int? id;
  final String? name;
  final int? serviceId;
  final String? iconSvg;

  CategoryDetails({
    this.id,
    this.name,
    this.serviceId,
    this.iconSvg,
  });

  CategoryDetails copyWith({
    int? id,
    String? name,
    int? serviceId,
    String? iconSvg,
  }) =>
      CategoryDetails(
        id: id ?? this.id,
        name: name ?? this.name,
        serviceId: serviceId ?? this.serviceId,
        iconSvg: iconSvg ?? this.iconSvg,
      );

  factory CategoryDetails.fromRawJson(String str) =>
      CategoryDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CategoryDetails.fromJson(Map<String, dynamic> json) =>
      CategoryDetails(
        id: (json["id"] as num?)?.toInt(),
        name: json["name"],
        serviceId: (json["service_id"] as num?)?.toInt(),
        iconSvg: json["icon_svg"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "service_id": serviceId,
        "icon_svg": iconSvg,
      };
}

class AddonDetails {
  final double amountPaid;
  final AddOnModel? addons;

  AddonDetails({
    required this.amountPaid,
    required this.addons,
  });

  factory AddonDetails.fromJson(Map<String, dynamic> json) => AddonDetails(
        amountPaid: (json['amount_paid'] as num?)?.toDouble() ?? 0.0,
        addons: json["addon"] == null ? null: AddOnModel.fromMap(json["addon"]),
      );

  Map<String, dynamic> toJson() => {
        'amount_paid': amountPaid,
        'addons': addons,
      };
}


        // addons: json["addons"] == null
        //     ? []
        //     : List<AddOnModel>.from(
        //         json["addons"]!.map((x) => AddOnModel.fromMap(x['addon']))),