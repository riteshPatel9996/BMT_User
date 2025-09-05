import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';

class CartItem {
  final ServiceModel service;
  final int? questionOptionId;
  final List<AddOnModel> addons;
  final Map<int, dynamic> addonSelections;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int categoryId;
  final String? couponCode;

  CartItem({
    required this.service,
    this.questionOptionId,
    List<AddOnModel>? addons,
    Map<int, dynamic>? addonSelections,
    this.packageId,
    this.packageBookingId,
    this.isPackageServiceBooking = false,
    required this.categoryId,
    this.couponCode,
  }) : addons = addons ?? [],
       addonSelections = addonSelections ?? {};

  Map<String, dynamic> toMap() {
    return {
      'service': service.toJson(),
      'question_option_id': questionOptionId,
      'addons': addons.map((addon) => addon.toMap()).toList(),
      'addon_selections': addonSelections,
      'package_id': packageId,
      'package_booking_id': packageBookingId,
      'is_package_service_booking': isPackageServiceBooking,
      'category_id': categoryId,
      'coupon_code': couponCode,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, ServiceModel service) {
    return CartItem(
      service: service,
      questionOptionId: map['question_option_id'],
      addons: (map['addons'] as List<dynamic>?)
          ?.map((addonMap) => AddOnModel.fromMap(addonMap))
          .toList() ?? [],
      addonSelections: (map['addon_selections'] as Map<String, dynamic>?)?.map(
        (key, value) => MapEntry(int.parse(key), value),
      ) ?? {},
      packageId: map['package_id'],
      packageBookingId: map['package_booking_id'],
      isPackageServiceBooking: map['is_package_service_booking'] ?? false,
      categoryId: map['category_id'] is int 
          ? map['category_id'] 
          : int.tryParse(map['category_id'].toString()) ?? 0,
      couponCode: map['coupon_code'],
    );
  }

  CartItem copyWith({
    ServiceModel? service,
    int? questionOptionId,
    List<AddOnModel>? addons,
    Map<int, dynamic>? addonSelections,
    int? packageId,
    int? packageBookingId,
    bool? isPackageServiceBooking,
    int? categoryId,
    String? couponCode,
  }) {
    return CartItem(
      service: service ?? this.service,
      questionOptionId: questionOptionId ?? this.questionOptionId,
      addons: addons ?? this.addons,
      addonSelections: addonSelections ?? this.addonSelections,
      packageId: packageId ?? this.packageId,
      packageBookingId: packageBookingId ?? this.packageBookingId,
      isPackageServiceBooking: isPackageServiceBooking ?? this.isPackageServiceBooking,
      categoryId: categoryId ?? this.categoryId,
      couponCode: couponCode ?? this.couponCode,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.service.id == service.id &&
        other.questionOptionId == questionOptionId;
  }

  @override
  int get hashCode => service.id.hashCode ^ questionOptionId.hashCode;
} 