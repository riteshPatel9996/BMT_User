import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/profile/model/booking_detail_model.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/model/user_services_booking_detail.dart';
import 'package:bookmytask/feature/profile/repository/supabase_profile_repository.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/exceptions/failure.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../../../core/services/http/http_service_provider.dart';
import '../../task/models/user_package.dart';
import '../../user/model/address_model.dart';
import '../model/service_booking_model.dart';
import '../model/billing_shipping_address_model.dart';
import '../model/user_package_details_model.dart';

final profileRepositoryProvider = Provider((ref) => SupabaseProfileRepository(
    ref, ref.watch(supabaseDatabaseProvider), ref.watch(httpServiceProvider)));

abstract class ProfileRepository {
  Future<void> addTaskmanRating(RatingModel rating);

  Future<void> saveAddress(AddressModel address);

  Future<Either<Failure, List<AddressModel>>> fetchAddress(String userId);

  Future<void> updateAddress(AddressModel address);

  Future<void> deleteAddress(String userId, String addressId);

  // Future<Either<Failure, List<UserPackage>>> getUserPackageBookings(
  //     String userId);

  Future<Either<Failure, List<UserPackage>>> fetchUserPackageBookingDetails(
      int? packageId, String userId);

  Future<Either<Failure, List<MultipleServiceBookingModel>>>
      fetchServicesBookings(int? packageId, String userId);

  Future<void> addRating(RatingModel rating);

  Future<void> updateNote(
      {required int bookingId, required String userId, required String note});

  Future<Either<Failure, List<FaqModel>>> fetchFAQsByKey(String key);

  Future<Either<Failure, List<FaqModel>>> fetchFAQsByKeyWithSearch(
      String key, String searchQuery);

  Future<Either<Failure, Map<String, dynamic>>> addMoneyToWalletApi({
    required double amount,
  });

  Future<Either<Failure, WalletModel>> fetchWalletBalanceById(String userId);

  Future<Either<Failure, List<UserServiceBooking>>> getUserServiceBookings();

  Future<Either<Failure, List<UserPackage>>> getUserPackageBookingsApi();

  Future<Either<Failure, PackageBookingDetailsResponse>> getUserPackageBookingDetailsApi(int packageBookingId);

  Future<Either<Failure, BookingDetailsModel>> getBookingDetails(int bookingId);

  Future<Either<Failure, Map<String, dynamic>>> submitEnterpriseVerification({
    required String businessName,
    required String businessContactNumber,
    required String gstNumber,
    required String msmeNumber,
    required BillingShippingAddressModel billingAddress,
    BillingShippingAddressModel? shippingAddress,
  });

  Future<Either<Failure, String>> fetchLatestEnterpriseStatus(
      String userId);

  Future<Either<Failure, Map<String, dynamic>>> redeemGiftVoucher({
    required String code,
  });

  Future<Either<Failure, String>> deleteUser();

  Future<Either<Failure, String>> generateReferralCode();

  Future<Either<Failure, String>> sendReferralSms({
    required String phone,
    required String referralUrl,
  });
}