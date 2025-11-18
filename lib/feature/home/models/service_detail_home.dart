class ServiceDetailsHomeResponse {
  final int id;
  final String name;
  final String type;
  final String imageUrl;
  final String description;
  final int? flowId;
  final int? serviceClassificationId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool softDelete;
  final String pricingType;
  final int? duration;
  final String? durationUnit;
  final int avgDuration;
  final int? totalServicesOffered;
  final double? startingPrice;
  final double preBookingAddonDiscount;
  final double price;
  final int unitQuantity;
  final String unitType;
  final String? discountType;
  final double discountValue;
  final double finalPrice;
  final String membershipTypeForDiscount;
  final List<String> categoryNames;

  ServiceDetailsHomeResponse({
    required this.id,
    required this.name,
    required this.type,
    required this.imageUrl,
    required this.description,
    this.flowId,
    this.serviceClassificationId,
    required this.createdAt,
    required this.updatedAt,
    required this.softDelete,
    required this.pricingType,
    this.duration,
    this.durationUnit,
    required this.avgDuration,
    this.totalServicesOffered,
    this.startingPrice,
    required this.preBookingAddonDiscount,
    required this.price,
    required this.unitQuantity,
    required this.unitType,
    this.discountType,
    required this.discountValue,
    required this.finalPrice,
    required this.membershipTypeForDiscount,
    required this.categoryNames,
  });

  factory ServiceDetailsHomeResponse.fromJson(Map<String, dynamic> json) {
    return ServiceDetailsHomeResponse(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      imageUrl: json['image_url'] ?? '',
      description: json['description'] ?? '',
      flowId: json['flow_id'],
      serviceClassificationId: json['service_classification_id'],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
      softDelete: json['soft_delete'] ?? false,
      pricingType: json['pricing_type'] ?? '',
      duration: json['duration'],
      durationUnit: json['duration_unit'],
      avgDuration: json['avg_duration'] ?? 0,
      totalServicesOffered: json['total_services_offered'],
      startingPrice: json['starting_price']?.toDouble(),
      preBookingAddonDiscount: (json['pre_booking_addon_discount'] ?? 0).toDouble(),
      price: (json['price'] ?? 0).toDouble(),
      unitQuantity: json['unit_quantity'] ?? 0,
      unitType: json['unit_type'] ?? '',
      discountType: json['discount_type'],
      discountValue: (json['discount_value'] ?? 0).toDouble(),
      finalPrice: (json['final_price'] ?? 0).toDouble(),
      membershipTypeForDiscount: json['membership_type_for_discount'] ?? '',
      categoryNames: (json['category_names'] as List<dynamic>? ?? [])
          .map((category) => category.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'image_url': imageUrl,
      'description': description,
      'flow_id': flowId,
      'service_classification_id': serviceClassificationId,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'soft_delete': softDelete,
      'pricing_type': pricingType,
      'duration': duration,
      'duration_unit': durationUnit,
      'avg_duration': avgDuration,
      'total_services_offered': totalServicesOffered,
      'starting_price': startingPrice,
      'pre_booking_addon_discount': preBookingAddonDiscount,
      'price': price,
      'unit_quantity': unitQuantity,
      'unit_type': unitType,
      'discount_type': discountType,
      'discount_value': discountValue,
      'final_price': finalPrice,
      'membership_type_for_discount': membershipTypeForDiscount,
      'category_names': categoryNames,
    };
  }
}