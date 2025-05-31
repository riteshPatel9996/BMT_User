// class ServiceModel {
//   int? id;
//   String? name;
//   String? type;
//   String? description;
//   int? serviceClassificationId;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//   bool? softDelete;
//   String? pricingType;
//   int? duration;
//   String? durationUnit;
//   num? avgDuration;
//   int? totalServicesOffered;
//   int? startingPrice;
//   num? preBookingAddonDiscount;
//   num? price;
//   String? discountType;
//   num? discountValue;
//   num? finalPrice;
//   String? membershipTypeForDiscount;
//   int? categoryId;
//   int? tagId;
//
//   ServiceModel({
//     this.id,
//     this.name,
//     this.type,
//     this.description,
//     this.serviceClassificationId,
//     this.createdAt,
//     this.updatedAt,
//     this.softDelete,
//     this.pricingType,
//     this.duration,
//     this.durationUnit,
//     this.avgDuration,
//     this.totalServicesOffered,
//     this.startingPrice,
//     this.preBookingAddonDiscount,
//     this.price,
//     this.discountType,
//     this.discountValue,
//     this.finalPrice,
//     this.membershipTypeForDiscount,
//     this.categoryId,
//     this.tagId,
//   });
//
//   factory ServiceModel.fromJson(Map<String, dynamic> json) {
//     return ServiceModel(
//       id: json['id'],
//       name: json['name'],
//       type: json['type'],
//       description: json['description'],
//       serviceClassificationId: json['service_classification_id'],
//       createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
//       updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
//       softDelete: json['soft_delete'],
//       pricingType: json['pricing_type'],
//       duration: json['duration'],
//       durationUnit: json['duration_unit'],
//       avgDuration: json['avg_duration'],
//       totalServicesOffered: json['total_services_offered'],
//       startingPrice: json['starting_price'],
//       preBookingAddonDiscount: json['pre_booking_addon_discount'],
//       price: json['price'],
//       discountType: json['discount_type'],
//       discountValue: json['discount_value'],
//       finalPrice: json['final_price'],
//       membershipTypeForDiscount: json['membership_type_for_discount'],
//       categoryId: json['category_id'],
//       tagId: json['tag_id'],
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'name': name,
//       'type': type,
//       'description': description,
//       'service_classification_id': serviceClassificationId,
//       'created_at': createdAt?.toIso8601String(),
//       'updated_at': updatedAt?.toIso8601String(),
//       'soft_delete': softDelete,
//       'pricing_type': pricingType,
//       'duration': duration,
//       'duration_unit': durationUnit,
//       'avg_duration': avgDuration,
//       'total_services_offered': totalServicesOffered,
//       'starting_price': startingPrice,
//       'pre_booking_addon_discount': preBookingAddonDiscount,
//       'price': price,
//       'discount_type': discountType,
//       'discount_value': discountValue,
//       'final_price': finalPrice,
//       'membership_type_for_discount': membershipTypeForDiscount,
//       'category_id': categoryId,
//       'tag_id': tagId,
//     };
//   }
// }

class ServiceModel {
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
  String? unitType;
  num? unitQuantity;
  bool? enabled;

  ServiceModel({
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
    this.unitType,
    this.unitQuantity,
    this.enabled,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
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
      unitType: json['unit_type'],
      unitQuantity: json['unit_quantity'],
      enabled: json['enabled'],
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
      'unit_type': unitType,
      'unit_quantity': unitQuantity,
      'enabled': enabled,
    };
  }
}