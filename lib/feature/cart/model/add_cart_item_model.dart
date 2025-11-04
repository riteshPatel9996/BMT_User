import 'dart:convert';
import 'package:bookmytask/feature/cart/model/cart_action_enum.dart';

class CartOperationRequest {
  final CartAction action;
  final ServiceItem? service;
  final List<InputAddon>? addons;
  final int? packageId;
  final int? packageBookingId;
  final int? packageServiceId;
  final int? selectedServiceOptionId;
  final int? serviceId;
  final int? bookingId;
  final InputAddon? addon;
  final int? addonId;
  final CartInfo? cartInfo;

  CartOperationRequest({
    required this.action,
    this.service,
    this.addons,
    this.packageId,
    this.packageBookingId,
    this.packageServiceId,
    this.selectedServiceOptionId,
    this.serviceId,
    this.bookingId,
    this.addon,
    this.addonId,
    this.cartInfo,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'action': action.value,
    };

    if (service != null) {
      map['service'] = service!.toMap();
    }
    if (addons != null) {
      map['addons'] = addons!.map((x) => x.toMap()).toList();
    }
    if (packageId != null) {
      map['package_id'] = packageId;
    }
    if (packageBookingId != null) {
      map['package_booking_id'] = packageBookingId;
    }
    if (packageServiceId != null) {
      map['package_service_id'] = packageServiceId;
    }
    if (selectedServiceOptionId != null) {
      map['selected_service_option_id'] = selectedServiceOptionId;
    }
    if (serviceId != null) {
      map['service_id'] = serviceId;
    }
    if (bookingId != null) {
      map['booking_id'] = bookingId;
    }
    if (addon != null) {
      // Single addon should also be sent as addons array to match API format
      map['addons'] = [addon!.toMap()];
    }
    if (addonId != null) {
      map['addon_id'] = addonId;
    }
    if (cartInfo != null) {
      map['cart_info'] = cartInfo!.toMap();
    }

    return map;
  }

  String toJson() => json.encode(toMap());

  factory CartOperationRequest.fromMap(Map<String, dynamic> map) {
    return CartOperationRequest(
      action: CartAction.fromValue(map['action']) ?? CartAction.get,
      service: map['service'] != null ? ServiceItem.fromMap(map['service']) : null,
      addons: map['addons'] != null
          ? List<InputAddon>.from(
          (map['addons'] as List).map((x) => InputAddon.fromMap(x)))
          : null,
      packageId: map['package_id'] as int?,
      packageBookingId: map['package_booking_id'] as int?,
      packageServiceId: map['package_service_id'] as int?,
      selectedServiceOptionId: map['selected_service_option_id'] as int?,
      serviceId: map['service_id'] as int?,
      bookingId: map['booking_id'] as int?,
      addon: map['addon'] != null 
          ? InputAddon.fromMap(map['addon']) 
          : (map['addons'] != null && (map['addons'] as List).length == 1)
              ? InputAddon.fromMap((map['addons'] as List).first)
              : null,
      addonId: map['addon_id'] as int?,
      cartInfo: map['cart_info'] != null ? CartInfo.fromMap(map['cart_info']) : null,
    );
  }

  factory CartOperationRequest.fromJson(String source) =>
      CartOperationRequest.fromMap(json.decode(source));

  @override
  String toString() {
    return 'CartOperationRequest(action: $action, service: $service, addons: $addons, packageId: $packageId, packageBookingId: $packageBookingId, packageServiceId: $packageServiceId, selectedServiceOptionId: $selectedServiceOptionId, serviceId: $serviceId, bookingId: $bookingId, addon: $addon, addonId: $addonId, cartInfo: $cartInfo)';
  }
}

/// Service item model for cart operations
class ServiceItem {
  final int serviceId;
  final int? questionOptionId;
  final SpecialOptionConfig? specialOptionConfig;

  ServiceItem({
    required this.serviceId,
    this.questionOptionId,
    this.specialOptionConfig,
  });

  Map<String, dynamic> toMap() {
    return {
      'service_id': serviceId,
      'question_option_id': questionOptionId,
      'special_option_config': specialOptionConfig?.toMap(),
    };
  }

  String toJson() => json.encode(toMap());

  factory ServiceItem.fromMap(Map<String, dynamic> map) {
    return ServiceItem(
      serviceId: map['service_id'] as int,
      questionOptionId: map['question_option_id'] as int?,
      specialOptionConfig: map['special_option_config'] != null
          ? SpecialOptionConfig.fromMap(map['special_option_config'])
          : null,
    );
  }

  factory ServiceItem.fromJson(String source) =>
      ServiceItem.fromMap(json.decode(source));

  @override
  String toString() {
    return 'ServiceItem(serviceId: $serviceId, questionOptionId: $questionOptionId, specialOptionConfig: $specialOptionConfig)';
  }
}

/// Input addon model for cart operations
class InputAddon {
  final int id;
  final int serviceId;
  final int? selectedTypeId;
  final int? count;
  final int? selectedQuestionOptionId;
  final List<InputBookingAddonServiceMapping>? selectedServicesUnderAddon;

  InputAddon({
    required this.id,
    required this.serviceId,
    this.selectedTypeId,
    this.count,
    this.selectedQuestionOptionId,
    this.selectedServicesUnderAddon,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'id': id,
      'service_id': serviceId,
    };
    
    // Only include non-null fields to match API format
    if (selectedTypeId != null) {
      map['selected_type_id'] = selectedTypeId;
    }
    if (count != null) {
      map['count'] = count;
    }
    if (selectedQuestionOptionId != null) {
      map['selected_question_option_id'] = selectedQuestionOptionId;
    }
    if (selectedServicesUnderAddon != null && selectedServicesUnderAddon!.isNotEmpty) {
      map['selected_services_under_addon'] = selectedServicesUnderAddon!.map((x) => x.toMap()).toList();
    }
    
    return map;
  }

  String toJson() => json.encode(toMap());

  factory InputAddon.fromMap(Map<String, dynamic> map) {
    return InputAddon(
      id: map['id'] as int,
      serviceId: map['service_id'] as int,
      selectedTypeId: map['selected_type_id'] as int?,
      count: map['count'] as int?,
      selectedQuestionOptionId: map['selected_question_option_id'] as int?,
      selectedServicesUnderAddon: map['selected_services_under_addon'] != null
          ? List<InputBookingAddonServiceMapping>.from(
          (map['selected_services_under_addon'] as List)
              .map((x) => InputBookingAddonServiceMapping.fromMap(x)))
          : null,
    );
  }

  factory InputAddon.fromJson(String source) =>
      InputAddon.fromMap(json.decode(source));

  @override
  String toString() {
    return 'InputAddon(id: $id, serviceId: $serviceId, selectedTypeId: $selectedTypeId, count: $count, selectedQuestionOptionId: $selectedQuestionOptionId, selectedServicesUnderAddon: $selectedServicesUnderAddon)';
  }
}

/// Cart info model for updating cart information
class CartInfo {
  final String? name;
  final String? phone;
  final int? addressId;
  final String? scheduleSlot;
  final String? note;
  final int? categoryId;
  final bool? addMembership;
  final String? couponCode;

  CartInfo({
    this.name,
    this.phone,
    this.addressId,
    this.scheduleSlot,
    this.note,
    this.categoryId,
    this.addMembership,
    this.couponCode,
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
    };
  }

  String toJson() => json.encode(toMap());

  factory CartInfo.fromMap(Map<String, dynamic> map) {
    return CartInfo(
      name: map['name'] as String?,
      phone: map['phone'] as String?,
      addressId: map['address_id'] as int?,
      scheduleSlot: map['schedule_slot'] as String?,
      note: map['note'] as String?,
      categoryId: map['category_id'] as int?,
      addMembership: map['add_membership'] as bool?,
      couponCode: map['coupon_code'] as String?,
    );
  }

  factory CartInfo.fromJson(String source) =>
      CartInfo.fromMap(json.decode(source));

  @override
  String toString() {
    return 'CartInfo(name: $name, phone: $phone, addressId: $addressId, scheduleSlot: $scheduleSlot, note: $note, categoryId: $categoryId, addMembership: $addMembership, couponCode: $couponCode)';
  }
}

/// Special option config model
class SpecialOptionConfig {
  // Add fields based on your actual special option configuration
  final Map<String, dynamic>? config;

  SpecialOptionConfig({this.config});

  Map<String, dynamic> toMap() {
    return config ?? {};
  }

  String toJson() => json.encode(toMap());

  factory SpecialOptionConfig.fromMap(Map<String, dynamic> map) {
    return SpecialOptionConfig(config: map);
  }

  factory SpecialOptionConfig.fromJson(String source) =>
      SpecialOptionConfig.fromMap(json.decode(source));

  @override
  String toString() => 'SpecialOptionConfig(config: $config)';
}

/// Input booking addon service mapping model
class InputBookingAddonServiceMapping {
  final int serviceId;
  final int? selectedQuestionOptionId;

  InputBookingAddonServiceMapping({
    required this.serviceId,
    this.selectedQuestionOptionId,
  });

  Map<String, dynamic> toMap() {
    return {
      'service_id': serviceId,
      'selected_question_option_id': selectedQuestionOptionId,
    };
  }

  String toJson() => json.encode(toMap());

  factory InputBookingAddonServiceMapping.fromMap(Map<String, dynamic> map) {
    return InputBookingAddonServiceMapping(
      serviceId: map['service_id'] as int,
      selectedQuestionOptionId: map['selected_question_option_id'] as int?,
    );
  }

  factory InputBookingAddonServiceMapping.fromJson(String source) =>
      InputBookingAddonServiceMapping.fromMap(json.decode(source));

  @override
  String toString() {
    return 'InputBookingAddonServiceMapping(serviceId: $serviceId, selectedQuestionOptionId: $selectedQuestionOptionId)';
  }
}