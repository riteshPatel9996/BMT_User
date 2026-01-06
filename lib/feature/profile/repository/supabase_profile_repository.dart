import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/profile/model/user_services_booking_detail.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../task/models/faq_model.dart';
import '../model/booking_detail_model.dart';
import '../model/service_booking_model.dart';
import '../model/rating_model.dart';
import '../model/billing_shipping_address_model.dart';
import '../model/user_package_details_model.dart';

class SupabaseProfileRepository implements ProfileRepository {
  final Ref ref;
  final SupabaseClient supabase;
  final HttpService httpService;

  SupabaseProfileRepository(this.ref, this.supabase, this.httpService);

  @override
  Future<void> saveAddress(AddressModel address) async {
    try {
      await supabase.from('address').insert(address.toMap());
    } catch (e) {
      throw Failure(e.toString(), 0);
    }
  }

  @override
  Future<Either<Failure, List<AddressModel>>> fetchAddress(
      String userId) async {
    try {
      final response = await supabase
          .from('address')
          .select('*, user:user_id(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      final addresses =
          response.map<AddressModel>((e) => AddressModel.fromMap(e)).toList();
      return Right(addresses);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<void> updateAddress(AddressModel address) async {
    try {
      await supabase
          .from('address')
          .update(address.toMap())
          .eq('id', address.id!)
          .eq('user_id', address.userId!);
    } catch (e) {
      throw Failure(e.toString(), 0);
    }
  }


  @override
  Future<void> deleteAddress(String userId, String addressId) async {
    try {
      await supabase
          .from('address')
          .delete()
          .eq('id', addressId)
          .eq('user_id', userId);
    } catch (e) {
      throw Failure(e.toString(), 0);
    }
  }

  // @override
  // Future<Either<Failure, List<UserPackage>>> getUserPackageBookings(
  //     String userId) async {
  //   try {
  //     final response = await supabase.rpc('get_user_package_bookings',
  //       params: {'_user_id': userId},
  //     );
  //     final userPackages = (response as List)
  //         .map((json) => UserPackage.fromJson(json))
  //         .toList();
  //     userPackages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
  //     for (var package in userPackages) {
  //       print("Package::::::: ${package.toJson()}");
  //     }
  //     return Right(userPackages);
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  @override
  Future<Either<Failure, List<UserPackage>>> fetchUserPackageBookingDetails(int? packageId,
      String userId) async {
    try {
      final response = await supabase
          .rpc('get_user_package_booking', params: {'_user_id': userId, '_package_booking_id': packageId})
          .select();
      final bookings = response.map<UserPackage>((e) => UserPackage.fromJson(e)).toList();
      bookings.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

      return Right(bookings);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }


  @override
  Future<Either<Failure, List<MultipleServiceBookingModel>>> fetchServicesBookings(int? packageId,
      String userId) async {
    try {
      final response = await supabase
          .rpc('get_user_service_bookings', params: {'_user_id': userId, '_package_booking_id': packageId})
          .select();
      final bookings = response.map<MultipleServiceBookingModel>((e) {
        return MultipleServiceBookingModel.fromJson(e);
      }).toList();
      
      return Right(bookings);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  // @override
  // Future<void> addRating(RatingModel rating) async {
  //   try {
  //     await supabase.from('booking_ratings').insert(rating.toJson());
  //   } catch (e) {
  //     throw Failure(e.toString(), 0);
  //   }
  // }
  // @override
  // Future<void> addTaskmanRating(RatingModel rating) async {
  //   try {
  //     await supabase.from('taskman_ratings').insert(rating.toJson());
  //   } catch (e) {
  //     throw Failure(e.toString(), 0);
  //   }
  // }

  @override
  Future<void> updateNote({ required int bookingId,required String userId,required String note}) async {
    try {
      await supabase
          .from('bookings')
          .update({
        'note': note,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      })
          .eq('id', bookingId)
          .eq('user_id', userId);
    } catch (e) {
      throw Failure(e.toString(), 0);
    }
  }

  @override
  Future<Either<Failure, List<FaqModel>>> fetchFAQsByKey(String key) async {
    try {
      final response = await supabase
          .from('app_faq')
          .select('*')
          .eq('key', key)
          .order('id', ascending: true);

      final faqs = response.map<FaqModel>((e) => FaqModel.fromJson(e)).toList();
      return Right(faqs);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<FaqModel>>> fetchFAQsByKeyWithSearch(String key, String searchQuery) async {
    try {
      // If search query is empty, just fetch all FAQs for the key
      if (searchQuery.isEmpty) {
        final response = await supabase
            .from('app_faq')
            .select('*')
            .eq('key', key)
            .order('id', ascending: true);

        final faqs = response.map<FaqModel>((e) => FaqModel.fromJson(e)).toList();
        return Right(faqs);
      }

      // If search query is not empty, search in both question and answer fields
      final response = await supabase
          .from('app_faq')
          .select('*')
          .eq('key', key)
          .or('question.ilike.%$searchQuery%,answer.ilike.%$searchQuery%')
          .order('id', ascending: true);

      final faqs = response.map<FaqModel>((e) => FaqModel.fromJson(e)).toList();
      return Right(faqs);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addMoneyToWalletApi({
    required double amount,
  }) async {
    try {
      final requestBody = {
        'amount': amount,
      };
      debugPrint("Request Body: $requestBody");

      final response = await httpService.post(
        url: '/add_money_to_wallet',
        data: requestBody,
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            // Extract essential data needed for payment
            final razorpayOrderId = success.data['razorpay_order']?['id'];
            final paymentIntentId = success.data['payment_intent']?['id'];
            final amount = success.data['payment_intent']?['amount'];
            final status = success.data['payment_intent']?['status'];

            return Right({
              'razorpay_order_id': razorpayOrderId,
              'payment_intent_id': paymentIntentId,
              'amount': amount,
              'status': status,
              'message': success.data['message'],
            });
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during wallet top-up: $e', 500));
    }
  }

  @override
  Future<Either<Failure, WalletModel>> fetchWalletBalanceById(
      String userId) async {
    try {
      final response =
          await supabase.from('user_wallet').select().eq('user_id', userId);

      // Handle cases where multiple rows or no rows are returned
      if (response.isEmpty) {
        // No wallet record found, return wallet with 0 balance
        final emptyWallet = WalletModel(
          id: userId,
          balance: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        return Right(emptyWallet);
      } else if (response.length > 1) {
        // Multiple rows found, take the first one and log a warning
        debugPrint(
            'Warning: Multiple wallet records found for user $userId, using the first one');
        final balance = WalletModel.fromJson(response.first);
        return Right(balance);
      } else {
        // Exactly one row found (normal case)
        final balance = WalletModel.fromJson(response.first);
        return Right(balance);
      }
    } on PostgrestException catch (e) {
      debugPrint('Supabase Error: ${e.message}');
      return Left(Failure('Database error: ${e.message}', 500));
    } catch (e) {
      debugPrint('Exception in fetchWalletBalanceById: $e');
      return Left(Failure('Failed to fetch wallet balance: $e', 500));
    }
  }

  // API Function
  // @override
  // Future<Either<Failure, List<UserServiceBooking>>> getUserServiceBookings() async {
  //   try {
  //     debugPrint("Fetching user service bookings...");
  //
  //     final response = await httpService.post(
  //       url: '/get_user_service_bookings',
  //       data: {},
  //     );
  //
  //     return response.fold(
  //           (failure) {
  //         debugPrint('API Error: ${failure.message}');
  //         return Left(failure);
  //       },
  //             (success) {
  //           debugPrint('API Response Data: ${success.data}');
  //
  //           if (success.data != null) {
  //             try {
  //               // The response is directly an array of bookings, not wrapped in an object
  //               final List<dynamic> bookingsJson = success.data is List
  //                   ? success.data as List<dynamic>
  //                   : [];
  //
  //               if (bookingsJson.isEmpty) {
  //                 debugPrint("No bookings found in response");
  //                 return const Right([]);
  //               }
  //
  //               debugPrint("Processing ${bookingsJson.length} bookings...");
  //
  //               final List<UserServiceBooking> bookings = [];
  //               for (int i = 0; i < bookingsJson.length; i++) {
  //                 try {
  //                   debugPrint("Processing booking $i: ${bookingsJson[i]}");
  //                   final booking = UserServiceBooking.fromJson(bookingsJson[i]);
  //                   bookings.add(booking);
  //                   debugPrint("Successfully parsed booking $i");
  //                 } catch (e) {
  //                   debugPrint("ERROR parsing booking $i: $e");
  //                   debugPrint("Booking data: ${bookingsJson[i]}");
  //                   // Continue with other bookings instead of failing completely
  //                   continue;
  //                 }
  //               }
  //
  //               debugPrint("Successfully parsed ${bookings.length} out of ${bookingsJson.length} bookings");
  //               return Right(bookings);
  //
  //             } catch (e) {
  //               debugPrint("ERROR parsing bookings: $e");
  //               debugPrint("Full response data: ${success.data}");
  //               return Left(Failure('Failed to parse bookings data: $e', 500));
  //             }
  //           } else {
  //             debugPrint("ERROR: No data in response");
  //             return const Left(Failure('No data in response', 500));
  //           }
  //         }
  //
  //     );
  //   } catch (e) {
  //     debugPrint("EXCEPTION in getUserServiceBookings: $e");
  //     return Left(Failure('Exception occurred: $e', 500));
  //   }
  // }

  @override
  Future<Either<Failure, List<UserServiceBooking>>> getUserServiceBookings({
    int? packageBookingId,
  }) async {
    try {
      debugPrint("Fetching user service bookings with packageBookingId: $packageBookingId");

      final response = await httpService.post(
        url: '/get_user_service_bookings',
        data: {
          'package_booking_id': packageBookingId,
        },
      );

      return response.fold(
              (failure) {
            debugPrint('API Error: ${failure.message}');
            return Left(failure);
          },
              (success) {
            debugPrint('API Response Data: ${success.data}');

            if (success.data != null) {
              try {
                // The response is directly an array of bookings, not wrapped in an object
                final List<dynamic> bookingsJson = success.data is List
                    ? success.data as List<dynamic>
                    : [];

                if (bookingsJson.isEmpty) {
                  debugPrint("No bookings found in response");
                  return const Right([]);
                }
                debugPrint("Processing ${bookingsJson.length} bookings...");

                final List<UserServiceBooking> bookings = [];
                for (int i = 0; i < bookingsJson.length; i++) {
                  try {
                    debugPrint("Processing booking $i: ${bookingsJson[i]}");
                    final booking = UserServiceBooking.fromJson(bookingsJson[i]);
                    bookings.add(booking);
                    debugPrint("Successfully parsed booking $i");
                  } catch (e) {
                    debugPrint("ERROR parsing booking $i: $e");
                    debugPrint("Booking data: ${bookingsJson[i]}");
                    // Continue with other bookings instead of failing completely
                    continue;
                  }
                }
                debugPrint("Successfully parsed ${bookings.length} out of ${bookingsJson.length} bookings");
                return Right(bookings);
              } catch (e) {
                debugPrint("ERROR parsing bookings: $e");
                debugPrint("Full response data: ${success.data}");
                return Left(Failure('Failed to parse bookings data: $e', 500));
              }
            } else {
              debugPrint("ERROR: No data in response");
              return const Left(Failure('No data in response', 500));
            }

          }
      );
    } catch (e) {
      debugPrint("EXCEPTION in getUserServiceBookings: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  // API Function for package bookings
  @override
  Future<Either<Failure, List<UserPackage>>> getUserPackageBookingsApi() async {
    try {
      debugPrint("Fetching user package bookings...");

      final response = await httpService.post(
        url: '/get_user_package_bookings',
        data: {},
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');

          if (success.data != null) {
            try {
              // The response is directly an array of bookings, not wrapped in an object
              final List<dynamic> bookingsJson = success.data is List
                  ? success.data as List<dynamic>
                  : [];

              if (bookingsJson.isEmpty) {
                debugPrint("No package bookings found in response");
                return const Right([]);
              }

              debugPrint("Processing ${bookingsJson.length} package bookings...");

              final List<UserPackage> packages = [];
              for (int i = 0; i < bookingsJson.length; i++) {
                try {
                  debugPrint("Processing package booking $i: ${bookingsJson[i]}");
                  final package = UserPackage.fromJson(bookingsJson[i]);
                  packages.add(package);
                  debugPrint("Successfully parsed package booking $i");
                } catch (e) {
                  debugPrint("ERROR parsing package booking $i: $e");
                  debugPrint("Package booking data: ${bookingsJson[i]}");
                  // Continue with other bookings instead of failing completely
                  continue;
                }
              }

              debugPrint("Successfully parsed ${packages.length} out of ${bookingsJson.length} package bookings");
              return Right(packages);

            } catch (e) {
              debugPrint("ERROR parsing package bookings: $e");
              debugPrint("Full response data: ${success.data}");
              return Left(Failure('Failed to parse package bookings: $e', 500));
            }
          } else {
            debugPrint("ERROR: No data in response");
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in getUserPackageBookingsApi: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }
  // API Function for package booking details
  @override
  Future<Either<Failure, PackageBookingDetailsResponse>> getUserPackageBookingDetailsApi(int packageBookingId) async {
    try {
      debugPrint("Fetching user package booking details for ID: $packageBookingId");

      final response = await httpService.post(
        url: '/get_user_package_booking_details',
        data: {
          "package_booking_id": packageBookingId,
        },
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            try {
              if (success.data['message'] != null && success.data['package_booking'] == null) {
                // Handle "No booking found" or similar error messages
                final errorResponse = PackageBookingDetailsResponse.fromJson(success.data);
                debugPrint("API returned error: ${errorResponse.message}");
                return Left(Failure(errorResponse.message ?? 'No booking found', 404));
              }

              final packageBookingDetails = PackageBookingDetailsResponse.fromJson(success.data);
              debugPrint("Successfully parsed package booking details for ID: $packageBookingId");
              return Right(packageBookingDetails);
            } catch (parseError) {
              debugPrint("ERROR parsing package booking details: $parseError");
              return Left(Failure('Failed to parse package booking details: $parseError', 500));
            }
          } else {
            debugPrint("ERROR: No data in response");
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in getUserPackageBookingDetailsApi: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  // API Function
  @override
  Future<Either<Failure, BookingDetailsModel>> getBookingDetails(int bookingId) async {
    try {
      debugPrint("Fetching booking details for ID: $bookingId");

      final response = await httpService.post(
        url: '/get_user_service_booking_details', // Fixed endpoint to match Postman
        data: {
          "booking_id": bookingId,
        },
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            try {
              final BookingDetailsModel bookingDetails = BookingDetailsModel.fromJson(success.data);
              debugPrint("Successfully parsed booking details for ID: $bookingId");
              return Right(bookingDetails);
            } catch (parseError) {
              debugPrint("ERROR parsing booking details: $parseError");
              return Left(Failure('Failed to parse booking details: $parseError', 500));
            }
          } else {
            debugPrint("ERROR: No data in response");
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in getBookingDetails: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> submitEnterpriseVerification({
    required String businessName,
    required String businessContactNumber,
    required String gstNumber,
    required String msmeNumber,
    required BillingShippingAddressModel billingAddress,
    BillingShippingAddressModel? shippingAddress,
  }) async {
    try {
      debugPrint("Submitting enterprise verification...");
      final requestBody = {
        'business_name': businessName,
        'business_contact_number': businessContactNumber,
        'gst_number': gstNumber,
        'msme_number': msmeNumber,
        'billing_address': billingAddress.toMap(),
        'shipping_address': (shippingAddress ?? billingAddress).toMap(),
      };
      debugPrint("Request Body: $requestBody");
      final response = await httpService.post(
        url: '/submit_new_enterprise_for_verification',
        data: requestBody,
      );
      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            return Right(success.data);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in submitEnterpriseVerification: $e");
      return Left(Failure('Exception occurred during enterprise verification: $e', 500));
    }
  }

  @override
  Future<Either<Failure, String>> fetchLatestEnterpriseStatus(
      String userId) async {
    try {
      final response = await supabase
          .from('enterprise_verification_requests')
          .select('status')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(1)
          .single();

      return Right(response['status'] as String);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }


  @override
  Future<Either<Failure, Map<String, dynamic>>> redeemGiftVoucher({
    required String code,
  }) async {
    try {
      debugPrint("Redeeming gift voucher...");
      final requestBody = {
        'code': code,
      };
      debugPrint("Request Body: $requestBody");
      final response = await httpService.post(
        url: '/redeem_gift_voucher',
        data: requestBody,
      );
      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          if (failure == 400) {
            debugPrint('Voucher already redeemed');
          }
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            final responseData = success.data as Map<String, dynamic>;
            if (responseData['success'] == true) {
              debugPrint('Gift voucher redeemed successfully. Amount: ${responseData['amount']}');
            }
            return Right(responseData);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in redeemGiftVoucher: $e");
      return Left(Failure('Exception occurred during gift voucher redemption: $e', 500));
    }
  }

  @override
  Future<Either<Failure, String>> deleteUser() async {
    try {
      final response = await httpService.post(
        url: '/delete_user',
        data: {},
      );

      return response.fold(
            (failure) {
          return Left(failure);
        },
            (success) {
          if (success.data != null) {
            try {
              final message = success.data['message'] as String;
              return Right(message);
            } catch (parseError) {
              return Left(Failure('Failed to parse response data: $parseError', 500));
            }
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while deleting user: $e', 500));
    }
  }

  @override
  Future<Either<Failure, String>> generateReferralCode() async {
    try {
      final response = await httpService.get(
        '/generate_referral_code',
      );

      return response.fold(
            (failure) {
          return Left(failure);
        },
            (success) {
          if (success.data != null) {
            try {
              final referralCode = success.data['referralCode'] as String;
              return Right(referralCode);
            } catch (parseError) {
              return Left(Failure('Failed to parse response data: $parseError', 500));
            }
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while generating referral code: $e', 500));
    }
  }


  @override
  Future<Either<Failure, String>> sendReferralSms({
    required String phone,
    required String referralUrl,
  }) async {
    try {
      final response = await httpService.post(
        url: '/send_referral_sms',
        data: {
          'phone': phone,
          'referral_url': referralUrl,
        },
      );

      return response.fold(
            (failure) {
          return Left(failure);
        },
            (success) {
          if (success.data != null) {
            try {
              final smsSuccess = success.data['success'] as bool;

              if (smsSuccess) {
                final smsId = success.data['sms_sent'] as String;
                return Right(smsId);
              } else {
                return const Left(Failure('SMS sending failed', 500));
              }
            } catch (parseError) {
              return Left(Failure('Failed to parse response data: $parseError', 500));
            }
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while sending referral SMS: $e', 500));
    }
  }

  @override
  Future<Either<Failure, ProvideFeedbackResponse>> provideFeedback(
      RatingModel rating,
      ) async {
    try {
      final requestData = rating.toApiRequestJson();
      final response = await httpService.post(
        url: '/provide_feedback',
        data: requestData,
      );

      return response.fold(
            (failure) {
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            try {
              final feedbackResponse = ProvideFeedbackResponse.fromJson(success.data);
              return Right(feedbackResponse);
            } catch (parseError) {
              return Left(Failure('Failed to parse feedback response: $parseError', 500));
            }
          } else {
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred: $e', 500));
    }
  }
}