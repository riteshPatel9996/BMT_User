class ServiceModel {
  int? id;
  int? flowId;
  String? type;
  String? packageSubtype;
  String? name;
  String? description;
  String? imageUrl;
  num? price;
  num? startingPrice;
  String? discountType;
  num? discountValue;
  num? finalPrice;
  String? membershipName;
  String? membershipTypeForDiscount;
  String? pricingType;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? categories;
  List<int>? categoryIds;
  List<String>? categoryNames;
  String? unitType;
  num? unitQuantity;
  num? avgDurationBookingDetails;
  bool? enabled;
  bool? isHappyHour;
  Map<String, dynamic>? happyHourDiscount;

  ServiceModel({
    this.id,
    this.flowId,
    this.type,
    this.packageSubtype,
    this.name,
    this.description,
    this.imageUrl,
    this.price,
    this.startingPrice,
    this.discountType,
    this.discountValue,
    this.finalPrice,
    this.membershipName,
    this.membershipTypeForDiscount,
    this.pricingType,
    this.createdAt,
    this.updatedAt,
    this.categories,
    this.categoryIds,
    this.categoryNames,
    this.unitType,
    this.unitQuantity,
    this.avgDurationBookingDetails,
    this.enabled,
    this.happyHourDiscount,
    this.isHappyHour
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      flowId: json['flow_id'],
      type: json['type'],
      packageSubtype: json['sub_type'],
      name: json['name'],
      description: json['description'],
      imageUrl: json['image_url'],
      price: json['price'],
      startingPrice: json['starting_price'],
      discountType: json['discount_type'],
      discountValue: json['discount_value'],
      finalPrice: json['final_price'],
      membershipName: json['membership_name'],
      membershipTypeForDiscount: json['membership_type_for_discount'],
      pricingType: json['pricing_type'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
      categories: json['categories'] ?? [],
      categoryIds: json['category_ids'] != null
          ? List<int>.from(json['category_ids'])
          : null,
      categoryNames: json['category_names'] != null
          ? List<String>.from(json['category_names'])
          : null,
      unitType: json['unit_type'],
      unitQuantity: json['unit_quantity'],
      avgDurationBookingDetails: json['avg_duration'],
      enabled: json['enabled'],
      isHappyHour: json['is_happy_hour'],
      happyHourDiscount: json['happy_hour_discount'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'flow_id': flowId,
      'type': type,
      'sub_type': packageSubtype,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'price': price,
      'starting_price': startingPrice,
      'discount_type': discountType,
      'discount_value': discountValue,
      'final_price': finalPrice,
      'membership_name': membershipName,
      'membership_type_for_discount': membershipTypeForDiscount,
      'pricing_type': pricingType,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
      'categories': categories,
      'category_ids': categoryIds,
      'category_names': categoryNames,
      'unit_type': unitType,
      'unit_quantity': unitQuantity,
      'avg_duration': avgDurationBookingDetails,
      'enabled': enabled,
      'is_happy_hour': isHappyHour,
      'happy_hour_discount': happyHourDiscount,
    };
  }
}


class WalletModel {
  String? id;
  num? balance;
  DateTime? createdAt;
  DateTime? updatedAt;

  WalletModel({
    this.id,
    this.balance,
    this.createdAt,
    this.updatedAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['user_id'],
      balance: json['balance'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])?.toLocal()
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])?.toLocal()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': id,
      'balance': balance,
      'created_at': createdAt?.toUtc().toIso8601String(),
      'updated_at': updatedAt?.toUtc().toIso8601String(),
    };
  }
}