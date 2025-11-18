import 'dart:convert';

class BreakDownPrice {
  final List<Item>? items;
  final double? subtotal;
  final double? total;
  final double? taxes;
  final double? discounts; // Changed from List<Discount> to double
  final double? discountTotal; // Changed from int to double
  final double? walletDeduction;
  final double? toPay; // Maps to "final" in API
  final double? totalMembershipDiscountAvailed;
  final double? totalNonMembershipDiscountAvailed;
  final double? totalHappyHourDiscountAvailed;
  final double? totalCouponDiscountAvailed;
  final String? taxType;
  final double? cgst;
  final double? sgst;
  final double? igst;
  final double? gstPercentage;

  BreakDownPrice({
    this.items,
    this.subtotal,
    this.total,
    this.taxes,
    this.discounts,
    this.discountTotal,
    this.walletDeduction,
    this.toPay,
    this.totalMembershipDiscountAvailed,
    this.totalNonMembershipDiscountAvailed,
    this.totalHappyHourDiscountAvailed,
    this.totalCouponDiscountAvailed,
    this.taxType,
    this.cgst,
    this.sgst,
    this.igst,
    this.gstPercentage,
  });

  BreakDownPrice copyWith({
    List<Item>? items,
    double? subtotal,
    double? total,
    double? taxes,
    double? discounts,
    double? discountTotal,
    double? walletDeduction,
    double? toPay,
    double? totalMembershipDiscountAvailed,
    double? totalNonMembershipDiscountAvailed,
    double? totalHappyHourDiscountAvailed,
    double? totalCouponDiscountAvailed,
    String? taxType,
    double? cgst,
    double? sgst,
    double? igst,
    double? gstPercentage,
  }) =>
      BreakDownPrice(
        items: items ?? this.items,
        subtotal: subtotal ?? this.subtotal,
        total: total ?? this.total,
        taxes: taxes ?? this.taxes,
        discounts: discounts ?? this.discounts,
        discountTotal: discountTotal ?? this.discountTotal,
        walletDeduction: walletDeduction ?? this.walletDeduction,
        toPay: toPay ?? this.toPay,
        totalMembershipDiscountAvailed: totalMembershipDiscountAvailed ?? this.totalMembershipDiscountAvailed,
        totalNonMembershipDiscountAvailed: totalNonMembershipDiscountAvailed ?? this.totalNonMembershipDiscountAvailed,
        totalHappyHourDiscountAvailed: totalHappyHourDiscountAvailed ?? this.totalHappyHourDiscountAvailed,
        totalCouponDiscountAvailed: totalCouponDiscountAvailed ?? this.totalCouponDiscountAvailed,
        taxType: taxType ?? this.taxType,
        cgst: cgst ?? this.cgst,
        sgst: sgst ?? this.sgst,
        igst: igst ?? this.igst,
        gstPercentage: gstPercentage ?? this.gstPercentage,
      );

  factory BreakDownPrice.fromRawJson(String str) => BreakDownPrice.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BreakDownPrice.fromJson(Map<String, dynamic> json) {
    // Handle nested "breakdown" structure
    final breakdown = json["breakdown"] ?? json;

    return BreakDownPrice(
      items: breakdown["items"] == null ? [] : List<Item>.from(breakdown["items"]!.map((x) => Item.fromJson(x))),
      subtotal: (breakdown["subtotal"] as num?)?.toDouble(),
      total: (breakdown["total"] as num?)?.toDouble(),
      taxes: (breakdown["taxes"] as num?)?.toDouble(),
      discounts: (breakdown["discounts"] as num?)?.toDouble(),
      discountTotal: (breakdown["discount_total"] as num?)?.toDouble(),
      walletDeduction: (breakdown["wallet_deduction"] as num?)?.toDouble(),
      toPay: (breakdown["final"] as num?)?.toDouble(), // Maps to "final" in API
      totalMembershipDiscountAvailed: (breakdown["total_membership_discount_availed"] as num?)?.toDouble(),
      totalNonMembershipDiscountAvailed: (breakdown["total_non_membership_discount_availed"] as num?)?.toDouble(),
      totalHappyHourDiscountAvailed: (breakdown["total_happy_hour_discount_availed"] as num?)?.toDouble(),
      totalCouponDiscountAvailed: (breakdown["total_coupon_discount_availed"] as num?)?.toDouble(),
      taxType: breakdown["tax_type"] as String?,
      cgst: (breakdown["cgst"] as num?)?.toDouble(),
      sgst: (breakdown["sgst"] as num?)?.toDouble(),
      igst: (breakdown["igst"] as num?)?.toDouble(),
      gstPercentage: (breakdown["gst_percentage"] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    "subtotal": subtotal,
    "total": total,
    "taxes": taxes,
    "discounts": discounts,
    "discount_total": discountTotal,
    "wallet_deduction": walletDeduction,
    "final": toPay, // Maps to "final" in API
    "total_membership_discount_availed": totalMembershipDiscountAvailed,
    "total_non_membership_discount_availed": totalNonMembershipDiscountAvailed,
    "total_happy_hour_discount_availed": totalHappyHourDiscountAvailed,
    "total_coupon_discount_availed": totalCouponDiscountAvailed,
    "tax_type": taxType,
    "cgst": cgst,
    "sgst": sgst,
    "igst": igst,
    "gst_percentage": gstPercentage,
  };
}

class Item {
  final String? name;
  final double? amount;
  final String? type;
  final double? taxes; // New field
  final double? discountAmount; // New field
  final bool? isMembershipDiscount; // New field
  final String? discountDescription; // New field
  final int? referenceId; // New field
  final int? batchId; // New field
  final String? paymentStatus; // New field
  final String? discountType; // New field
  final int? bookingId; // New field

  Item({
    this.name,
    this.amount,
    this.type,
    this.taxes,
    this.discountAmount,
    this.isMembershipDiscount,
    this.discountDescription,
    this.referenceId,
    this.batchId,
    this.paymentStatus,
    this.discountType,
    this.bookingId,
  });

  Item copyWith({
    String? name,
    double? amount,
    String? type,
    double? taxes,
    double? discountAmount,
    bool? isMembershipDiscount,
    String? discountDescription,
    int? referenceId,
    int? batchId,
    String? paymentStatus,
    String? discountType,
    int? bookingId,
  }) =>
      Item(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        taxes: taxes ?? this.taxes,
        discountAmount: discountAmount ?? this.discountAmount,
        isMembershipDiscount: isMembershipDiscount ?? this.isMembershipDiscount,
        discountDescription: discountDescription ?? this.discountDescription,
        referenceId: referenceId ?? this.referenceId,
        batchId: batchId ?? this.batchId,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        discountType: discountType ?? this.discountType,
        bookingId: bookingId ?? this.bookingId,
      );

  factory Item.fromRawJson(String str) => Item.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    name: json["name"],
    amount: (json["amount"] as num?)?.toDouble(),
    type: json["type"],
    taxes: (json["taxes"] as num?)?.toDouble(),
    discountAmount: (json["discount_amount"] as num?)?.toDouble(),
    isMembershipDiscount: json["is_membership_discount"],
    discountDescription: json["discount_description"],
    referenceId: _parseInt(json["reference_id"]), // Handle both string and int
    batchId: _parseInt(json["batch_id"]), // Handle both string and int
    paymentStatus: json["payment_status"],
    discountType: json["discount_type"],
    bookingId: _parseInt(json["booking_id"]), // Handle both string and int
  );

  // Helper method to parse int from string or int
  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    if (value is num) return value.toInt();
    return null;
  }

  Map<String, dynamic> toJson() => {
    "name": name,
    "amount": amount,
    "type": type,
    "taxes": taxes,
    "discount_amount": discountAmount,
    "is_membership_discount": isMembershipDiscount,
    "discount_description": discountDescription,
    "reference_id": referenceId,
    "batch_id": batchId,
    "payment_status": paymentStatus,
    "discount_type": discountType,
    "booking_id": bookingId,
  };
}

// Keep the Discount class if you need it for other purposes
class Discount {
  final String? name;
  final double? amount;
  final String? type;
  final bool? isMembershipDiscount;
  final String? planName;

  Discount({
    this.name,
    this.amount,
    this.type,
    this.isMembershipDiscount,
    this.planName,
  });

  Discount copyWith({
    String? name,
    double? amount,
    String? type,
    bool? isMembershipDiscount,
    String? planName,
  }) =>
      Discount(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        isMembershipDiscount: isMembershipDiscount ?? this.isMembershipDiscount,
        planName: planName ?? this.planName,
      );

  factory Discount.fromRawJson(String str) => Discount.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Discount.fromJson(Map<String, dynamic> json) => Discount(
    name: json["name"],
    amount: (json["amount"] as num?)?.toDouble(),
    type: json["type"],
    isMembershipDiscount: json["is_membership_discount"],
    planName: json["plan_name"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "amount": amount,
    "type": type,
    "is_membership_discount": isMembershipDiscount,
    "plan_name": planName,
  };
}