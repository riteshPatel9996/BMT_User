import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';

class BookingData {
  final String? notes;
  final AddressModel? address;
  final String? name;
  final DateTime? taskSchedule;
  // final CouponModel? coupons;
  final List<AddOnModel> addons;
  final String? phoneNumber;
  final double? subTotal;
  final BreakDownPrice? priceBreakdown;

  BookingData({
    this.notes,
    this.address,
    this.name,
    this.taskSchedule,
    // this.coupons,
    List<AddOnModel>? addons,
    this.phoneNumber,
    this.subTotal,
    this.priceBreakdown,
  }) : addons = addons ?? [];

  get service => null;

  BookingData copyWith({
    String? notes,
    AddressModel? address,
    String? name,
    DateTime? taskSchedule,
    CouponModel? coupons,
    List<AddOnModel>? addons,
    String? phoneNumber,
    double? subTotal,
    BreakDownPrice? priceBreakdown,
  }) {
    return BookingData(
      notes: notes ?? this.notes,
      address: address ?? this.address,
      name: name ?? this.name,
      taskSchedule: taskSchedule ?? this.taskSchedule,
      // coupons: coupons ?? this.coupons,
      addons: addons ?? this.addons,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      subTotal: subTotal ?? this.subTotal,
      priceBreakdown: priceBreakdown ?? this.priceBreakdown,
    );
  }
}

// class Booking {
//   final String? notes;
//   final int? addressId;
//   final String? name;
//   final String? phoneNumber;
//   final String? taskSchedule;
//   // final int? couponId;
//   final List<int>? addonIds;
//
//   Booking({
//     this.notes,
//     this.addressId,
//     this.name,
//     this.phoneNumber,
//     this.taskSchedule,
//     // this.couponId,
//     this.addonIds,
//   });
//
//   factory Booking.fromBookingData(BookingData data) {
//     return Booking(
//       notes: data.notes,
//       addressId: data.address?.id,
//       name: data.name,
//       phoneNumber: data.phoneNumber,
//       taskSchedule: data.taskSchedule?.toUtc().toString(),
//       // couponId: data.coupons?.couponId,
//       addonIds: data.addons.isNotEmpty
//           ? data.addons.map((addon) => addon.id!).toList()
//           : null,
//     );
//   }
//
//   factory Booking.fromMap(Map<String, dynamic> map) {
//     return Booking(
//       notes: map['notes'] as String?,
//       addressId: map['addressId'] as int?,
//       name: map['name'] as String?,
//       phoneNumber: map['phone_number'] as String?,
//       taskSchedule: map['taskSchedule'] as String?,
//       // couponId: map['couponId'] as int?,
//       addonIds: map['addonIds'] != null
//           ? List<int>.from(map['addonIds'] as List<dynamic>)
//           : null,
//     );
//   }
//
//   Map<String, dynamic> toMap() {
//     return {
//       'notes': notes,
//       'addressId': addressId,
//       'name': name,
//       'phone_number': phoneNumber,
//       'taskSchedule': taskSchedule,
//       // 'couponId': couponId,
//       'addonIds': addonIds,
//     };
//   }
// }

