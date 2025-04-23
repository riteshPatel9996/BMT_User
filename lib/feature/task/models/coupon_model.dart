import 'dart:convert';

class CouponModel {
  final int? couponId;
  final String? couponName;

  CouponModel({
    this.couponId,
    this.couponName,
  });

  CouponModel copyWith({
    int? couponId,
    String? couponName,
  }) {
    return CouponModel(
      couponId: couponId ?? this.couponId,
      couponName: couponName ?? this.couponName,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'coupon_id': couponId,
      'coupon_name': couponName,
    };
  }

  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      couponId: map['coupon_id'] as int?,
      couponName: map['coupon_name'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory CouponModel.fromJson(String source) =>
      CouponModel.fromMap(json.decode(source));

  @override
  String toString() =>
      'CouponModel(couponId: $couponId, couponName: $couponName)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CouponModel &&
        other.couponId == couponId &&
        other.couponName == couponName;
  }

  @override
  int get hashCode => couponId.hashCode ^ couponName.hashCode;
}




