import 'dart:convert';

class BreakDownPrice {
  final List<Item>? items;
  final int? subtotal;
  final int? taxes;
  final List<Discount>? discounts;
  final int? discountTotal;
  final int? walletDeduction;
  final int? toPay;
  final int? totalMembershipDiscountAvailed;
  final int? totalNonMembershipDiscountAvailed;

  BreakDownPrice({
    this.items,
    this.subtotal,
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
    int? subtotal,
    int? taxes,
    List<Discount>? discounts,
    int? discountTotal,
    int? walletDeduction,
    int? toPay,
    int? totalMembershipDiscountAvailed,
    int? totalNonMembershipDiscountAvailed,
  }) =>
      BreakDownPrice(
        items: items ?? this.items,
        subtotal: subtotal ?? this.subtotal,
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
    subtotal: json["subtotal"],
    taxes: json["taxes"],
    discounts: json["discounts"] == null ? [] : List<Discount>.from(json["discounts"]!.map((x) => Discount.fromJson(x))),
    discountTotal: json["discountTotal"],
    walletDeduction: json["walletDeduction"],
    toPay: json["toPay"],
    totalMembershipDiscountAvailed: json["totalMembershipDiscountAvailed"],
    totalNonMembershipDiscountAvailed: json["totalNonMembershipDiscountAvailed"],
  );

  Map<String, dynamic> toJson() => {
    "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x.toJson())),
    "subtotal": subtotal,
    "taxes": taxes,
    "discounts": discounts == null ? [] : List<dynamic>.from(discounts!.map((x) => x.toJson())),
    "discountTotal": discountTotal,
    "walletDeduction": walletDeduction,
    "toPay": toPay,
    "totalMembershipDiscountAvailed": totalMembershipDiscountAvailed,
    "totalNonMembershipDiscountAvailed": totalNonMembershipDiscountAvailed,
  };
}

class Discount {
  final String? name;
  final int? amount;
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
    int? amount,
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
    amount: json["amount"],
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
  final int? amount;
  final String? type;

  Item({
    this.name,
    this.amount,
    this.type,
  });

  Item copyWith({
    String? name,
    int? amount,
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
    amount: json["amount"],
    type: json["type"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "amount": amount,
    "type": type,
  };
}