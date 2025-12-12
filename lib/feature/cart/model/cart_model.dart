import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../task/models/service_price_breakdown.dart';
import 'add_cart_item_model.dart';

class CartResponseModel {
  final Cart? cart;

  CartResponseModel({this.cart});

  Map<String, dynamic> toMap() {
    return {
      'cart': cart?.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory CartResponseModel.fromMap(Map<String, dynamic> map) {
    return CartResponseModel(
      cart: map['cart'] != null ? Cart.fromMap(map['cart']) : null,
    );
  }

  factory CartResponseModel.fromJson(String source) =>
      CartResponseModel.fromMap(json.decode(source));

  @override
  String toString() => 'CartOperationResponse(cart: $cart)';
}

class Cart {
  final String? name;
  final String? phone;
  final int? addressId;
  final String? scheduleSlot;
  final String? note;
  final int? categoryId;
  final bool addMembership;
  final String? couponCode;
  final List<ServiceItemDetail> serviceItems;
  final List<AddonDetail>? addons;
  final List<AddonDetailInfo>? addonsDetails;
  final PackageData? packageData;
  final PackageBookingData? packageBookingData;
  final BreakDownPrice? pricingSummary;
  final int version;
  final DateTime updatedAt;

  Cart({
    this.name,
    this.phone,
    this.addressId,
    this.scheduleSlot,
    this.note,
    this.categoryId,
    required this.addMembership,
    this.couponCode,
    required this.serviceItems,
    this.addons,
    this.addonsDetails,
    this.packageData,
    this.packageBookingData,
    this.pricingSummary,
    required this.version,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'address_id': addressId,
      'schedule_slot': scheduleSlot,
      'note': note,
      'category_id': categoryId,
      'add_membership': addMembership,
      'coupon_code': couponCode,
      'service_items': serviceItems.map((x) => x.toMap()).toList(),
      'addons': addons?.map((x) => x.toMap()).toList(),
      'addons_details': addonsDetails?.map((x) => x.toMap()).toList(),
      'package_data': packageData?.toMap(),
      'package_booking_data': packageBookingData?.toMap(),
      'pricing_summary': pricingSummary?.toJson(),
      'version': version,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory Cart.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 Cart.fromMap - Processing map: $map");
      
      return Cart(
        name: map['name'] as String?,
        phone: map['phone'] as String?,
        addressId: map['address_id'] as int?,
        scheduleSlot: map['schedule_slot'] as String?,
        note: map['note'] as String?,
        categoryId: map['category_id'] as int?,
        addMembership: map['add_membership'] as bool? ?? false,
        couponCode: map['coupon_code'] as String?,
        serviceItems: map['service_items'] != null
            ? (map['service_items'] as List).map((x) {
                try {
                  return ServiceItemDetail.fromMap(x);
                } catch (e) {
                  debugPrint("❌ Error parsing service item: $e");
                  debugPrint("❌ Service item data: $x");
                  rethrow;
                }
              }).toList()
            : [],
        addons: map['addons'] != null
            ? List<AddonDetail>.from(
                (map['addons'] as List).map((x) => AddonDetail.fromMap(x)))
            : null,
        addonsDetails: map['addons_details'] != null
            ? List<AddonDetailInfo>.from(
                (map['addons_details'] as List).map((x) => AddonDetailInfo.fromMap(x)))
            : null,
        packageData: map['package_data'] != null
            ? PackageData.fromMap(map['package_data'])
            : null,
        packageBookingData: map['package_booking_data'] != null
            ? PackageBookingData.fromMap(map['package_booking_data'])
            : null,
        pricingSummary: map['pricing_breakdown'] != null
            ? BreakDownPrice.fromJson(map['pricing_breakdown'])
            : null,
        version: (map['version'] as int?) ?? 1, // Handle null version
        updatedAt: map['updated_at'] != null 
            ? DateTime.parse(map['updated_at'] as String)
            : DateTime.now(), // Handle null updatedAt
      );
    } catch (e) {
      debugPrint("❌ Error in Cart.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory Cart.fromJson(String source) => Cart.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Cart(name: $name, phone: $phone, addressId: $addressId, scheduleSlot: $scheduleSlot, note: $note, categoryId: $categoryId, addMembership: $addMembership, couponCode: $couponCode, serviceItems: $serviceItems, addons: $addons, version: $version, updatedAt: $updatedAt)';
  }
}

class ServiceItemDetail {
  final int serviceId;
  final int? questionOptionId;
  final SpecialOptionConfig? specialOptionConfig;
  final ServiceDetail service;
  final ItemPricingDetail? pricing;

  ServiceItemDetail({
    required this.serviceId,
    this.questionOptionId,
    this.specialOptionConfig,
    required this.service,
    this.pricing,
  });

  Map<String, dynamic> toMap() {
    return {
      'service_id': serviceId,
      'question_option_id': questionOptionId,
      'special_option_config': specialOptionConfig?.toMap(),
      'service': service.toMap(),
      'pricing': pricing?.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory ServiceItemDetail.fromMap(Map<String, dynamic> map) {
    try {
      // Safely parse serviceId with null check
      final serviceId = map['service_id'];
      if (serviceId == null) {
        throw Exception('service_id is required in ServiceItemDetail');
      }
      
      return ServiceItemDetail(
        serviceId: serviceId as int,
        questionOptionId: map['question_option_id'] as int?,
        specialOptionConfig: map['special_option_config'] != null
            ? SpecialOptionConfig.fromMap(map['special_option_config'])
            : null,
        service: ServiceDetail.fromMap(map['service']),
        pricing: map['pricing'] != null 
            ? ItemPricingDetail.fromMap(map['pricing'])
            : null,
      );
    } catch (e) {
      debugPrint("❌ Error in ServiceItemDetail.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory ServiceItemDetail.fromJson(String source) =>
      ServiceItemDetail.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceItemDetail(serviceId: $serviceId, questionOptionId: $questionOptionId, specialOptionConfig: $specialOptionConfig, service: $service, pricing: $pricing)';
  }
}

/// Service detail model
class ServiceDetail {
  final String name;
  final String description;
  final double avgDuration;
  final Category categories;

  ServiceDetail({
    required this.name,
    required this.description,
    required this.avgDuration,
    required this.categories,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'avg_duration': avgDuration,
      'categories': categories.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory ServiceDetail.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 ServiceDetail.fromMap - Processing map: $map");
      
      return ServiceDetail(
        name: map['name'] as String? ?? 'Unknown Service',
        description: map['description'] as String? ?? '',
        avgDuration: (map['avg_duration'] as num?)?.toDouble() ?? 1.0,
        categories: map['categories'] != null && (map['categories'] as List).isNotEmpty
            ? Category.fromMap(map['categories'][0]) // Taking first category
            : Category(id: 0, name: 'Unknown', icon: ''), // Default category
      );
    } catch (e) {
      debugPrint("❌ Error in ServiceDetail.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory ServiceDetail.fromJson(String source) =>
      ServiceDetail.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceDetail(name: $name, description: $description, avgDuration: $avgDuration)';
  }
}

/// Pricing detail model (updated to match response structure)
class ItemPricingDetail {
  final int? id;
  final int? serviceId;
  final double price;
  final int? unitQuantity;
  final String? unitType;
  final double? discountFactor;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool? softDelete;
  final DiscountDetail? discount;
  final double finalPrice;

  ItemPricingDetail({
    this.id,
    this.serviceId,
    required this.price,
    this.unitQuantity,
    this.unitType,
    this.discountFactor,
    this.createdAt,
    this.updatedAt,
    this.softDelete,
    this.discount,
    required this.finalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'price': price,
      'unit_quantity': unitQuantity,
      'unit_type': unitType,
      'discount_factor': discountFactor,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'soft_delete': softDelete,
      'discount': discount?.toMap(),
      'final_price': finalPrice,
    };
  }

  String toJson() => json.encode(toMap());

  factory ItemPricingDetail.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 ItemPricingDetail.fromMap - Processing map: $map");

      // API can send minimal pricing object in cart: { price, final_price, discount }
      final dynamic idValue = map['id'] ?? map['service_option_id'];
      final dynamic serviceIdValue = map['service_id'];

      final dynamic priceValue = map['price'];
      if (priceValue == null) {
        throw Exception('price is null in ItemPricingDetail');
      }

      DateTime? createdAt;
      DateTime? updatedAt;
      if (map['created_at'] != null) {
        createdAt = DateTime.tryParse(map['created_at'] as String);
      }
      if (map['updated_at'] != null) {
        updatedAt = DateTime.tryParse(map['updated_at'] as String);
      }

      return ItemPricingDetail(
        id: (idValue is int) ? idValue : (idValue is String ? int.tryParse(idValue) : null),
        serviceId: (serviceIdValue is int)
            ? serviceIdValue
            : (serviceIdValue is String ? int.tryParse(serviceIdValue) : null),
        price: (priceValue as num).toDouble(),
        unitQuantity: map['unit_quantity'] as int? ?? 1,
        unitType: map['unit_type'] as String? ?? 'HOURS',
        discountFactor: map['discount_factor'] != null
            ? (map['discount_factor'] as num).toDouble()
            : null,
        createdAt: createdAt,
        updatedAt: updatedAt,
        softDelete: map['soft_delete'] as bool? ?? false,
        discount: map['discount'] != null ? DiscountDetail.fromMap(map['discount']) : null,
        finalPrice: map['final_price'] != null
            ? (map['final_price'] as num).toDouble()
            : 0.0,
      );
    } catch (e) {
      debugPrint("❌ Error in ItemPricingDetail.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory ItemPricingDetail.fromJson(String source) =>
      ItemPricingDetail.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PricingDetail(id: $id, serviceId: $serviceId, price: $price, unitQuantity: $unitQuantity, unitType: $unitType, discountFactor: $discountFactor, createdAt: $createdAt, updatedAt: $updatedAt, softDelete: $softDelete, discount: $discount, finalPrice: $finalPrice)';
  }
}

/// Discount detail model
class DiscountDetail {
  final int id;
  final int serviceId;
  final int? planId;
  final String discountType;
  final double? flatDiscount;
  final double? percentageDiscount;
  final DateTime createdAt;
  final DateTime updatedAt;

  DiscountDetail({
    required this.id,
    required this.serviceId,
    this.planId,
    required this.discountType,
    this.flatDiscount,
    this.percentageDiscount,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'plan_id': planId,
      'discount_type': discountType,
      'flat_discount': flatDiscount,
      'percentage_discount': percentageDiscount,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory DiscountDetail.fromMap(Map<String, dynamic> map) {
    try {
      // Handle both service_id and service_option_id field names
      final serviceIdValue = map['service_id'] ?? map['service_option_id'];
      
      // Safely parse id with null check
      final id = map['id'];
      if (id == null) throw Exception('id is null in DiscountDetail');
      
      // Safely parse serviceId with null check
      if (serviceIdValue == null) throw Exception('service_id/service_option_id is null in DiscountDetail');
      
      return DiscountDetail(
        id: id as int,
        serviceId: serviceIdValue as int,
        planId: map['plan_id'] as int?,
        discountType: map['discount_type'] as String,
        flatDiscount: map['flat_discount'] != null
            ? (map['flat_discount'] as num).toDouble()
            : null,
        percentageDiscount: map['percentage_discount'] != null
            ? (map['percentage_discount'] as num).toDouble()
            : null,
        createdAt: DateTime.parse(map['created_at']),
        updatedAt: DateTime.parse(map['updated_at']),
      );
    } catch (e) {
      print('Error parsing DiscountDetail: $e');
      print('Map data: $map');
      rethrow;
    }
  }

  factory DiscountDetail.fromJson(String source) =>
      DiscountDetail.fromMap(json.decode(source));

  @override
  String toString() {
    return 'DiscountDetail(id: $id, serviceId: $serviceId, planId: $planId, discountType: $discountType, flatDiscount: $flatDiscount, percentageDiscount: $percentageDiscount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

/// Addon detail model (for response)
class AddonDetail {
  final int id;
  final int? selectedTypeId;
  final int? count; // Made nullable to handle null from API
  final int? selectedQuestionOptionId;
  final int serviceId;
  final List<SelectedServiceUnderAddon> selectedServicesUnderAddon;

  AddonDetail({
    required this.id,
    this.selectedTypeId,
    this.count, // Made optional
    this.selectedQuestionOptionId,
    required this.serviceId,
    required this.selectedServicesUnderAddon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'selected_type_id': selectedTypeId,
      'count': count,
      'selected_question_option_id': selectedQuestionOptionId,
      'service_id': serviceId,
      'selected_services_under_addon':
          selectedServicesUnderAddon.map((x) => x.toMap()).toList(),
    };
  }

  String toJson() => json.encode(toMap());

  factory AddonDetail.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 AddonDetail.fromMap - Processing map: $map");
      
      return AddonDetail(
        id: map['id'] as int? ?? 0,
        selectedTypeId: map['selected_type_id'] as int?,
        count: map['count'] as int?, // Cast as nullable int
        selectedQuestionOptionId: map['selected_question_option_id'] as int?,
        serviceId: map['service_id'] as int? ?? 0,
        selectedServicesUnderAddon: map['selected_services_under_addon'] != null
            ? List<SelectedServiceUnderAddon>.from(
                (map['selected_services_under_addon'] as List)
                    .map((x) => SelectedServiceUnderAddon.fromMap(x)))
            : [], // Handle null with empty list
      );
    } catch (e) {
      debugPrint("❌ Error in AddonDetail.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory AddonDetail.fromJson(String source) =>
      AddonDetail.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddonDetail(id: $id, selectedTypeId: $selectedTypeId, count: $count, selectedQuestionOptionId: $selectedQuestionOptionId, serviceId: $serviceId, selectedServicesUnderAddon: $selectedServicesUnderAddon)';
  }
}

/// Selected service under addon model
class SelectedServiceUnderAddon {
  final int serviceId;
  final int selectedQuestionOptionId;

  SelectedServiceUnderAddon({
    required this.serviceId,
    required this.selectedQuestionOptionId,
  });

  Map<String, dynamic> toMap() {
    return {
      'service_id': serviceId,
      'selected_question_option_id': selectedQuestionOptionId,
    };
  }

  String toJson() => json.encode(toMap());

  factory SelectedServiceUnderAddon.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 SelectedServiceUnderAddon.fromMap - Processing map: $map");
      
      return SelectedServiceUnderAddon(
        serviceId: map['service_id'] as int? ?? 0,
        selectedQuestionOptionId: map['selected_question_option_id'] as int? ?? 0,
      );
    } catch (e) {
      debugPrint("❌ Error in SelectedServiceUnderAddon.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory SelectedServiceUnderAddon.fromJson(String source) =>
      SelectedServiceUnderAddon.fromMap(json.decode(source));

  @override
  String toString() {
    return 'SelectedServiceUnderAddon(serviceId: $serviceId, selectedQuestionOptionId: $selectedQuestionOptionId)';
  }
}

class Category {
  final int id;
  final String name;
  final String icon;

  Category({
    required this.id,
    required this.name,
    required this.icon,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
    };
  }

  String toJson() => json.encode(toMap());

  factory Category.fromMap(Map<String, dynamic> map) {
    try {
      debugPrint("🔍 Category.fromMap - Processing map: $map");
      
      return Category(
        id: map['id'] as int? ?? 0,
        name: map['name'] as String? ?? 'Unknown Category',
        icon: map['icon'] as String? ?? '',
      );
    } catch (e) {
      debugPrint("❌ Error in Category.fromMap: $e");
      debugPrint("❌ Map data: $map");
      rethrow;
    }
  }

  factory Category.fromJson(String source) =>
      Category.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Category(id: $id, name: $name, icon: $icon)';
  }
}

class PackageData {
  final int id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String name;
  final String description;
  final int packageTypeId;
  final String packageType;
  final bool isActive;
  final int? serviceId;
  final int startingPrice;
  final int averageServiceDuration;
  final List<String> keywords;
  final String? imageUrl;
  final int? selectedServiceOptionId; // Add this to store the selected option
  final ItemPricingDetail? pricing; // Add pricing field

  PackageData({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.name,
    required this.description,
    required this.packageTypeId,
    required this.packageType,
    required this.isActive,
    this.serviceId,
    required this.startingPrice,
    required this.averageServiceDuration,
    required this.keywords,
    this.imageUrl,
    this.selectedServiceOptionId,
    this.pricing,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'name': name,
      'description': description,
      'package_type_id': packageTypeId,
      'package_type': packageType,
      'is_active': isActive,
      'service_id': serviceId,
      'starting_price': startingPrice,
      'average_service_duration': averageServiceDuration,
      'keywords': keywords,
      'image_url': imageUrl,
      'selected_service_option_id': selectedServiceOptionId,
      'pricing': pricing?.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory PackageData.fromMap(Map<String, dynamic> map) {
    return PackageData(
      id: map['id']?.toInt() ?? 0,
      createdAt: DateTime.parse(map['created_at']),
      updatedAt: DateTime.parse(map['updated_at']),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      packageTypeId: map['package_type_id']?.toInt() ?? 0,
      packageType: map['package_type'] ?? '',
      isActive: map['is_active'] ?? false,
      serviceId: map['service_id']?.toInt(),
      startingPrice: map['starting_price']?.toInt() ?? 0,
      averageServiceDuration: map['average_service_duration']?.toInt() ?? 0,
      keywords: List<String>.from(map['keywords'] ?? []),
      imageUrl: map['image_url'],
      selectedServiceOptionId: map['selected_service_option_id']?.toInt(),
      pricing: map['pricing'] != null ? ItemPricingDetail.fromMap(map['pricing']) : null,
    );
  }

  factory PackageData.fromJson(String source) =>
      PackageData.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PackageData(id: $id, name: $name, packageType: $packageType, startingPrice: $startingPrice)';
  }
}

class AddonPricing {
  final double price;
  final AddonDiscount? discount;
  final double finalPrice;

  AddonPricing({
    required this.price,
    this.discount,
    required this.finalPrice,
  });

  Map<String, dynamic> toMap() {
    return {
      'price': price,
      'discount': discount?.toMap(),
      'final_price': finalPrice,
    };
  }

  String toJson() => json.encode(toMap());

  factory AddonPricing.fromMap(Map<String, dynamic> map) {
    return AddonPricing(
      price: (map['price'] ?? 0).toDouble(),
      discount: map['discount'] != null ? AddonDiscount.fromMap(map['discount']) : null,
      finalPrice: (map['final_price'] ?? 0).toDouble(),
    );
  }

  factory AddonPricing.fromJson(String source) =>
      AddonPricing.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddonPricing(price: $price, discount: $discount, finalPrice: $finalPrice)';
  }
}

class AddonDiscount {
  final double amount;
  final String type;
  final String description;
  final bool isMembershipDiscount;

  AddonDiscount({
    required this.amount,
    required this.type,
    required this.description,
    required this.isMembershipDiscount,
  });

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'type': type,
      'description': description,
      'is_membership_discount': isMembershipDiscount,
    };
  }

  String toJson() => json.encode(toMap());

  factory AddonDiscount.fromMap(Map<String, dynamic> map) {
    return AddonDiscount(
      amount: (map['amount'] ?? 0).toDouble(),
      type: map['type'] ?? '',
      description: map['description'] ?? '',
      isMembershipDiscount: map['is_membership_discount'] ?? false,
    );
  }

  factory AddonDiscount.fromJson(String source) =>
      AddonDiscount.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddonDiscount(amount: $amount, type: $type, description: $description, isMembershipDiscount: $isMembershipDiscount)';
  }
}

class AddonDetailInfo {
  final int id;
  final int serviceId;
  final String name;
  final String description;
  final String pricingModel;
  final int? selectedTypeId;
  final String? selectedTypeName;
  final int? selectedQuestionOptionId;
  final String? selectedQuestionOptionTitle;
  final int? count;
  final List<SelectedServiceUnderAddon> selectedServicesUnderAddon;
  final AddonPricing? pricing;

  AddonDetailInfo({
    required this.id,
    required this.serviceId,
    required this.name,
    required this.description,
    required this.pricingModel,
    this.selectedTypeId,
    this.selectedTypeName,
    this.selectedQuestionOptionId,
    this.selectedQuestionOptionTitle,
    this.count,
    required this.selectedServicesUnderAddon,
    this.pricing,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'service_id': serviceId,
      'name': name,
      'description': description,
      'pricing_model': pricingModel,
      'selected_type_id': selectedTypeId,
      'selected_type_name': selectedTypeName,
      'selected_question_option_id': selectedQuestionOptionId,
      'selected_question_option_title': selectedQuestionOptionTitle,
      'count': count,
      'selected_services_under_addon': selectedServicesUnderAddon.map((x) => x.toMap()).toList(),
      'pricing': pricing?.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory AddonDetailInfo.fromMap(Map<String, dynamic> map) {
    return AddonDetailInfo(
      id: map['id']?.toInt() ?? 0,
      serviceId: map['service_id']?.toInt() ?? 0,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      pricingModel: map['pricing_model'] ?? '',
      selectedTypeId: map['selected_type_id']?.toInt(),
      selectedTypeName: map['selected_type_name'],
      selectedQuestionOptionId: map['selected_question_option_id']?.toInt(),
      selectedQuestionOptionTitle: map['selected_question_option_title'],
      count: map['count']?.toInt(),
      selectedServicesUnderAddon: map['selected_services_under_addon'] != null
          ? List<SelectedServiceUnderAddon>.from(
              (map['selected_services_under_addon'] as List)
                  .map((x) => SelectedServiceUnderAddon.fromMap(x)))
          : [],
      pricing: map['pricing'] != null ? AddonPricing.fromMap(map['pricing']) : null,
    );
  }

  factory AddonDetailInfo.fromJson(String source) =>
      AddonDetailInfo.fromMap(json.decode(source));

  @override
  String toString() {
    return 'AddonDetailInfo(id: $id, name: $name, pricingModel: $pricingModel)';
  }
}

class PackageBookingData {
  final String? packageName;
  final String? packageType;
  final int? packageBookingId;
  final int? packageServiceId;

  PackageBookingData({
    this.packageName,
    this.packageType,
    this.packageBookingId,
    this.packageServiceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'package_name': packageName,
      'package_type': packageType,
      'package_booking_id': packageBookingId,
      'package_service_id': packageServiceId,
    };
  }

  String toJson() => json.encode(toMap());

  factory PackageBookingData.fromMap(Map<String, dynamic> map) {
    return PackageBookingData(
      packageName: map['package_name'] as String?,
      packageType: map['package_type'] as String?,
      packageBookingId: map['package_booking_id'] as int?,
      packageServiceId: map['package_service_id'] as int?,
    );
  }

  factory PackageBookingData.fromJson(String source) =>
      PackageBookingData.fromMap(json.decode(source));

  @override
  String toString() {
    return 'PackageBookingData(packageName: $packageName, packageType: $packageType, packageBookingId: $packageBookingId, packageServiceId: $packageServiceId)';
  }
}
