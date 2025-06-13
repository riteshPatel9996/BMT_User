import 'dart:convert';

class BreakDownPrice {
  final List<Item>? items;
  final double? subtotal;
  final double? total;
  final double? taxes;
  final List<Discount>? discounts;
  final int? discountTotal;
  final double? walletDeduction;
  final double? toPay;
  final double? totalMembershipDiscountAvailed;
  final double? totalNonMembershipDiscountAvailed;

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
  });

  BreakDownPrice copyWith({
    List<Item>? items,
    double? subtotal,
    double? total,
    double? taxes,
    List<Discount>? discounts,
    int? discountTotal,
    double? walletDeduction,
    double? toPay,
    double? totalMembershipDiscountAvailed,
    double? totalNonMembershipDiscountAvailed,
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
      );

  factory BreakDownPrice.fromRawJson(String str) => BreakDownPrice.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BreakDownPrice.fromJson(Map<String, dynamic> json) => BreakDownPrice(
    items: json["items"] == null ? [] : List<Item>.from(json["items"]!.map((x) => Item.fromJson(x))),
    subtotal: (json["subtotal"] as num?)?.toDouble(),
    total: (json["total"] as num?)?.toDouble(),
    taxes: (json["taxes"] as num?)?.toDouble(),
    discounts: json["discounts"] == null ? [] : List<Discount>.from(json["discounts"]!.map((x) => Discount.fromJson(x))),
    discountTotal: (json["discount_total"] as num?)?.toInt() ?? (json["total_discount"] as num?)?.toInt(),
    walletDeduction: (json["wallet_deduction"] as num?)?.toDouble(),
    toPay: (json["to_pay"] as num?)?.toDouble(),
    totalMembershipDiscountAvailed: (json["total_membership_discount_availed"] as num?)?.toDouble(),
    totalNonMembershipDiscountAvailed: (json["total_non_membership_discount_availed"] as num?)?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    "subtotal": subtotal,
    "total": total,
    "taxes": taxes,
    "discounts": discounts == null ? [] : List<dynamic>.from(discounts!.map((x) => x.toJson())),
    "discount_total": discountTotal,
    "wallet_deduction": walletDeduction,
    "to_pay": toPay,
    "total_membership_discount_availed": totalMembershipDiscountAvailed,
    "total_non_membership_discount_availed": totalNonMembershipDiscountAvailed,
  };
}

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

class Item {
  final String? name;
  final double? amount;
  final String? type;

  Item({
    this.name,
    this.amount,
    this.type,
  });

  Item copyWith({
    String? name,
    double? amount,
    String? type,
  }) =>
      Item(
        name: name ?? this.name,
        amount: amount ?? this.amount,
        type: type ?? this.type,
      );

  factory Item.fromRawJson(String str) => Item.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Item.fromJson(Map<String, dynamic> json) => Item(
    name: json["name"],
    amount: (json["amount"] as num?)?.toDouble(),
    type: json["type"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "amount": amount,
    "type": type,
  };
}