
class CouponResponse {
  final List<CouponModel> coupons;
  final int count;

  CouponResponse({
    required this.coupons,
    required this.count,
  });

  factory CouponResponse.fromJson(Map<String, dynamic> json) {
    return CouponResponse(
      coupons: (json['coupons'] as List<dynamic>? ?? [])
          .map((couponJson) => CouponModel.fromJson(couponJson))
          .toList(),
      count: json['count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'coupons': coupons.map((coupon) => coupon.toJson()).toList(),
      'count': count,
    };
  }
}

class CouponModel {
  final int id;
  final String code;
  final String name;
  final String shortDescription;
  final String description;
  final String discountType;
  final double discountValue;
  final double? maxDiscountAmount;
  final bool isCashback;
  final String? cashbackType;
  final double? cashbackValue;
  final double? maxCashbackAmount;
  final String? planName;

  CouponModel({
    required this.id,
    required this.code,
    required this.name,
    required this.shortDescription,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.maxDiscountAmount,
    required this.isCashback,
    this.cashbackType,
    this.cashbackValue,
    this.maxCashbackAmount,
    this.planName,
  });

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      id: json['id'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      shortDescription: json['short_description'] ?? '',
      description: json['description'] ?? '',
      discountType: json['discount_type'] ?? 'FLAT_AMOUNT',
      discountValue: (json['discount_value'] ?? 0).toDouble(),
      maxDiscountAmount: json['max_discount_amount']?.toDouble(),
      isCashback: json['is_cashback'] ?? false,
      cashbackType: json['cashback_type'],
      cashbackValue: json['cashback_value']?.toDouble(),
      maxCashbackAmount: json['max_cashback_amount']?.toDouble(),
      planName: json['plan_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'short_description': shortDescription,
      'description': description,
      'discount_type': discountType,
      'discount_value': discountValue,
      'max_discount_amount': maxDiscountAmount,
      'is_cashback': isCashback,
      'cashback_type': cashbackType,
      'cashback_value': cashbackValue,
      'max_cashback_amount': maxCashbackAmount,
      'plan_name': planName,
    };
  }
}
