class OfferingModel {
  int? id;
  String? type;
  String? name;
  String? description;
  num? price;
  num? startingPrice;
  String? discountType;
  num? discountValue;
  num? finalPrice;
  String? membershipName;
  String? pricingType;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? categories;

  OfferingModel({
    this.id,
    this.type,
    this.name,
    this.description,
    this.price,
    this.startingPrice,
    this.discountType,
    this.discountValue,
    this.finalPrice,
    this.membershipName,
    this.pricingType,
    this.createdAt,
    this.updatedAt,
    this.categories,
  });

  factory OfferingModel.fromJson(Map<String, dynamic> json) {
    return OfferingModel(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      description: json['description'],
      price: json['price'],
      startingPrice: json['starting_price'],
      discountType: json['discount_type'],
      discountValue: json['discount_value'],
      finalPrice: json['final_price'],
      membershipName: json['membership_name'],
      pricingType: json['pricing_type'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
      categories: json['categories'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'description': description,
      'price': price,
      'starting_price': startingPrice,
      'discount_type': discountType,
      'discount_value': discountValue,
      'final_price': finalPrice,
      'membership_name': membershipName,
      'pricing_type': pricingType,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'categories': categories,
    };
  }
}
