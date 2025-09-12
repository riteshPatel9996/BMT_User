import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/payment/provider/payment_enum.dart';
import 'package:bookmytask/feature/payment/repository/payment_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../task/models/booking_model.dart';
import '../../task/models/user_package.dart';

class SupabasePaymentRepository implements PaymentRepository {
  final Ref ref;
  final SupabaseClient supabase;
  final HttpService httpService;

  SupabasePaymentRepository(this.ref, this.supabase, this.httpService);

  /// Generic method to stream payment status by payment type
  @override
  Stream<Map<String, dynamic>?> streamPaymentStatus(PaymentType paymentType) {
    return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
      try {
        final userId = supabase.auth.currentUser?.id;
        if (userId == null) return null;

        final data = await supabase
            .from('payments')
            .select()
            .eq('user_id', userId)
            .eq('payment_for', paymentType.value)
            .order('created_at', ascending: false)
            .limit(1);

        if (data.isEmpty) {
          return null;
        }

        final paymentData = data.first;
        debugPrint('${paymentType.value} payment status: ${paymentData['status']} for user: $userId');
        return paymentData;
      } catch (e) {
        debugPrint('Error in streamPaymentStatus for ${paymentType.value}: $e');
        return null;
      }
    });
  }

  @override
  Stream<UserPackage?> streamPackageStatus(int packageId) {
    return supabase
        .from('user_package_bookings')
        .stream(primaryKey: ['id'])
        .eq('id', packageId)
        .map((data) {
      if (data.isEmpty) {
        return null;
      }
      final packageData = data.first;
      debugPrint('Got package status: ${packageData['status']}');
      return UserPackage.fromJson(packageData);
    })
        .handleError((error) {
      debugPrint('Error in real-time streamPackageStatus: $error');
      return null;
    });
  }

  @override
  Stream<BookingModel?> streamBookingStatus(int bookingId) {
    return supabase
        .from('bookings')
        .stream(primaryKey: ['id'])
        .eq('id', bookingId)
        .map((data) {
      if (data.isEmpty) {
        return null;
      }
      final bookingData = data.first;
      return BookingModel.fromJson(bookingData);
    })
        .handleError((error) {
      debugPrint('Error in real-time streamBookingStatus: $error');
      return null;
    });
  }

}