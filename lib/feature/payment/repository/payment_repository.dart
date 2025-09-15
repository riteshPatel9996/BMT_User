import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/payment/provider/payment_enum.dart';
import 'package:bookmytask/feature/payment/repository/supabase_payment_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/http/http_service_provider.dart';
import '../../task/models/booking_model.dart';
import '../../task/models/user_package.dart';


final paymentRepositoryProvider = Provider(
        (ref) => SupabasePaymentRepository(ref, ref.watch(supabaseDatabaseProvider), ref.watch(httpServiceProvider)));

abstract class PaymentRepository {

  Stream<Map<String, dynamic>?> streamPaymentStatus(PaymentType paymentType);

  Stream<UserPackage?> streamPackageStatus(int packageId);

  Stream<BookingModel?> streamBookingStatus(int bookingId);

}