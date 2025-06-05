import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/payment/repository/supabase_payment_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../task/models/booking_model.dart';

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      httpService: ref.watch(httpServiceProvider)
  );
});

abstract class PaymentRepository {

  Stream<BookingModel?> streamBookingStatus({
    required int bookingId,
    required String status,
  });

  Future<Either<Failure, Map<String, dynamic>>> createRazorpayOrder({
    required int amount,
  });

  Future<Either<Failure, bool>> updateBookingStatus({
    required int bookingId,
    required String status,
  });

}