import 'dart:developer';
import 'dart:convert'; // Added for json.decode
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/model/post_booking_addons_pricing_model.dart';
import 'package:bookmytask/feature/profile/model/reschedule_booking_model.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/multiservice_booking.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/models/service_paragraph_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/models/slot_availability_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:flutter/cupertino.dart';
import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_note_model.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/http/http_service.dart';
import '../../profile/model/booking_otp.dart';
import '../../profile/model/cancel_boking_model.dart';
import '../../profile/model/user_action_booking.dart';
import '../../profile/model/booking_addon.dart';
import '../models/service_banner_image_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  TaskRepositoryImpl(
      {required this.httpService, required this.supabaseDatabase});

  @override
  Future<Either<Failure, List<TagModel>>> getTags() async {
    try {
      final response = await supabaseDatabase
          .from('service_tags')
          .select()
          .eq('soft_delete', false);

      final tags = response.map((tag) => TagModel.fromMap(tag)).toList();

      return Right(tags);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  // @override
  // Future<Either<Failure, List<ServiceModel>>> getServices(
  //     int categoryId) async {
  //   log("Getting services for $categoryId");
  //   try {
  //     final response = await supabaseDatabase.rpc('get_services',
  //         params: {'_user_id': userId, '_category_id': categoryId});
  //     final services = (response as List)
  //         .map((service) => ServiceModel.fromJson(service))
  //         .toList();
  //
  //     return Right(services);
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }
  //
  // @override
  // Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
  //     int categoryId, int tagId) async {
  //   try {
  //     final response = await supabaseDatabase.rpc('get_services', params: {
  //       '_user_id': userId,
  //       '_category_id': categoryId,
  //       '_tag_id': tagId,
  //     });
  //
  //     final services = (response as List)
  //         .map((service) => ServiceModel.fromJson(service))
  //         .toList();
  //
  //     return Right(services);
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  //Package Questioning =====================================================

  @override
  Future<Either<Failure, int>> getServiceIdByPackageId(int packageId) async {
    try {
      final response = await supabaseDatabase
          .from('packages')
          .select('service_id')
          .eq('id', packageId)
          .single();

      return Right(response['service_id'] as int);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
  //Service Questioning =====================================================

  @override
  Future<Either<Failure, QuestionModel>> getInitialQuestion(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('questions_with_heirarchy_view')
          .select()
          .eq('service_id', serviceId)
          .isFilter('parent_question_id', null)
          .isFilter('parent_option_id', null)
          .eq('soft_delete', false)
          .single();

      return Right(QuestionModel.fromJson(response));
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<OptionModel>>> getQuestionOptions(
      int questionId, String userId, bool isPackage) async {
    print("QUESTION ID::::::: $questionId");
    try {
      final response = await supabaseDatabase.rpc('get_options_with_pricing',
          params: {
            '_user_id': userId,
            '_is_package': isPackage,
            '_question_id': questionId
          }).eq('soft_deleted', false);

      log("RESPONSE OPTIONS::::::::::::::: $response");

      final options = List<OptionModel>.from(
          response.map((option) => OptionModel.fromJson(option)));

      return Right(options);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<QuestionModel>>> getNextQuestions(
    int serviceId,
    int parentQuestionId,
    int parentOptionId,
  ) async {
    try {
      final response = await supabaseDatabase
          .from('questions_with_heirarchy_view')
          .select()
          .eq('service_id', serviceId)
          .eq('parent_question_id', parentQuestionId)
          .eq('parent_option_id', parentOptionId)
          .eq('soft_delete', false);

      final questions =
          response.map((question) => QuestionModel.fromJson(question)).toList();

      return Right(questions);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, ServiceModel>> getServiceById(int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('services')
          .select()
          .eq('id', serviceId)
          .single();

      return Right(ServiceModel.fromJson(response));
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, ServiceModel>> getPackageById(int packageId) async {
    try {
      final response = await supabaseDatabase
          .from('packages')
          .select()
          .eq('id', packageId)
          .single();

      return Right(ServiceModel.fromJson(response));
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceBannerImageModel>>> fetchServiceBannerImg(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('service_metadata_images')
          .select()
          .eq('service_id', serviceId)
          .eq('soft_delete', false);


      final notes = response.map((e) => ServiceBannerImageModel.fromMap(e)).toList();
      return Right(notes);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceParagraphModel>>> fetchServiceParagraph(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('service_paragraph')
          .select()
          .eq('service_id', serviceId)
          .eq('soft_delete', false);

      final notes = response.map((e) => ServiceParagraphModel.fromMap(e)).toList();
      return Right(notes);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList(
    int serviceId,
  ) async {
    try {
      final response = await supabaseDatabase
          .from('inclusion_exclusion_list_view')
          .select('*')
          .eq('service_id', serviceId);

      final list = response
          .map<InclusionExclusionModel>(
              (e) => InclusionExclusionModel.fromMap(e))
          .toList();

      return Right(list);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceNoteModel>>> fetchServiceNotes(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('service_notes')
          .select()
          .eq('service_id', serviceId);

      final notes = response.map((e) => ServiceNoteModel.fromMap(e)).toList();
      return Right(notes);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceProcedureStepModel>>> fetchProcedureSteps(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('service_procedure_steps')
          .select()
          .eq('service_id', serviceId)
          .order('step_order', ascending: true);

      final steps = response
          .map<ServiceProcedureStepModel>(
              (e) => ServiceProcedureStepModel.fromMap(e))
          .toList();

      return Right(steps);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<FaqModel>>> fetchFAQById(int serviceId) async {
    try {
      final res = await supabaseDatabase
          .from('service_faq')
          .select()
          .eq('service_id', serviceId);

      final faqList =
          (res as List).map((item) => FaqModel.fromJson(item)).toList();
      return Right(faqList);
    } catch (e) {
      if (e is PostgrestException) {
        if (e.code == 'PGRST116') {
          return const Left(Failure("FAQ not found", 404));
        }
      }
      return Left(Failure("Error fetching FAQ: $e", 500));
    }
  }

  @override
  Future<Either<Failure, BreakDownPrice>> getBreakdownPrice(
      String serviceId, List<Map<String, dynamic>>? addons, String? optionId, String? type,
      {String? packageId}) async {
    try {
      final requestPayload = {
        "service_id": serviceId,
        "option_id": optionId,
        "addons": addons,
        "type": type,
      };

      // Add package_id to payload if provided
      if (packageId != null) {
        requestPayload["package_id"] = packageId;
      }

      debugPrint("Request payload: $requestPayload");

      final response = await httpService.post(
        url: '/get_pricing_breakdown',
        data: requestPayload,
      );

      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null && success.data['breakdown'] != null) {
            debugPrint("Breakdown data: ${success.data['breakdown']}");
            final breakdown =
                BreakDownPrice.fromJson(success.data['breakdown']);
            debugPrint(
                "Successfully parsed breakdown. Total: ${breakdown.toPay}");
            return Right(breakdown);
          } else {
            debugPrint("ERROR: No breakdown data in response");
            return const Left(Failure('No breakdown data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in getBreakdownPrice: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, BreakDownPrice>> getMultiServiceBreakdownPrice(
      Map<String, dynamic> apiData) async {
    try {
      debugPrint("Multi-service request payload: $apiData");

      final response = await httpService.post(
        url: '/get_pricing_breakdown',
        data: apiData,
      );

      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null && success.data['breakdown'] != null) {
            debugPrint("Breakdown data: ${success.data['breakdown']}");
            final breakdown =
                BreakDownPrice.fromJson(success.data['breakdown']);
            debugPrint(
                "Successfully parsed multi-service breakdown. Total: ${breakdown.toPay}");
            return Right(breakdown);
          } else {
            debugPrint("ERROR: No breakdown data in response");
            return const Left(Failure('No breakdown data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in getMultiServiceBreakdownPrice: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  //Service=============================================================

  @override
  Future<Either<Failure, Map<String, dynamic>>> addBookingApi({
    BookingModel? booking,
  }) async {
    try {
      final requestBody = booking?.toJson() ?? {};
      debugPrint("Request Body: $requestBody");

      final response = await httpService.post(
        url: '/book_service',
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
            // Just return the essential data needed for payment
            final bookingId = success.data['booking']['id'] ?? 0;
            final razorpayOrderId = success.data['razorpay_order']?['id'];
            
            return Right({
              'booking_id': bookingId,
              'razorpay_order_id': razorpayOrderId,
            });
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during booking: $e', 500));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> addMultipleServiceBookingApi({
    required MultipleServiceBookingModel booking,
  }) async {
    try {
      final requestBody = booking.toJson();
      debugPrint("Multiple Service Booking Request: $requestBody");

      final response = await httpService.post(
        url: '/book_service',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          
          // Check if this is a slot availability error
          if (failure.message != null && failure.message!.contains('No availability at')) {
            // Extract error message and available slots
            final errorMessage = failure.message!;
            debugPrint('Slot availability error detected in repository: $errorMessage');
            
            // Return the failure with the slot availability error message
            return Left(Failure(
              errorMessage,
              failure.errorCode ?? 400,
            ));
          }
          
          debugPrint('Regular error, not slot availability related');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            final bookingId = success.data['booking']?['id'] ?? 0;
            final razorpayOrderId = success.data['razorpay_order']?['id'];
            return Right({
              'booking_id': bookingId,
              'razorpay_order_id': razorpayOrderId,
            });
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during booking: $e', 500));
    }
  }


  @override
  Future<Either<Failure, BookingModel>> fetchBookingById(int bookingId) async {
    try {
      final res = await supabaseDatabase
          .from('bookings')
          .select('*, service:service_id(*), address:address_id(*)')
          .eq('id', bookingId)
          .single();

      final booking = BookingModel.fromJson(res);
      return Right(booking);
    } catch (e) {
      if (e.toString().contains('Row not found')) {
        return const Left(Failure("Booking not found", 404));
      }
      return Left(Failure("Error fetching booking: $e", 500));
    }
  }

  @override
  Future<Either<Failure, UserPackage>> fetchPackageBookingById(
      int bookingId) async {
    try {
      final res = await supabaseDatabase
          .from('user_package_bookings')
          .select('*, package:package_id(*)')
          .eq('id', bookingId)
          .single();

      final booking = UserPackage.fromJson(res);
      return Right(booking);
    } catch (e) {
      if (e.toString().contains('Row not found')) {
        return const Left(Failure("Package booking not found", 404));
      }
      return Left(Failure("Error fetching booking: ${e.toString()}", 500));
    }
  }

  @override
  Future<Either<Failure, List<BookingModel>>> fetchAllServiceBookings() async {
    try {
      final res = await supabaseDatabase
          .from('bookings')
          .select('*, service:service_id(*), address:address_id(*)')
          .isFilter('package_booking_id', null)
          .order('created_at', ascending: false);

      final bookings = (res as List)
          .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(bookings);
    } catch (e) {
      return Left(Failure("Error fetching bookings: $e", 500));
    }
  }

  //Services and Package=============================================================

  @override
  Future<Either<Failure, List<ServiceModel>>> getServicesAndPackagesApi({
    required int categoryId,
    required int? tagId,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'category_id': categoryId,
      };
      if (tagId != null) {
        queryParams['tag_id'] = tagId;
      }

      final response = await httpService.get(
        '/get_services_and_packages',
        queryParams: queryParams,
      );
      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            final List<dynamic> dataList = success.data['offerings'] ?? [];
            debugPrint('Parsed offerings count: ${dataList.length}');

            final services =
                dataList.map((item) => ServiceModel.fromJson(item)).toList();

            return Right(services);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure(
          'Exception occurred while fetching services/packages: $e', 500));
    }
  }

  //Package=============================================================

  @override
  Future<Either<Failure, Map<String, dynamic>>> bookPackageApi({
    required int packageId,
    int? selectedServiceOptionId,
    required BreakDownPrice pricingBreakdown,
    required bool useWallet,
  }) async {
    try {
      final response = await httpService.post(
        url: '/book_package',
        data: {
          'package_id': packageId,
          'selected_service_option_id': selectedServiceOptionId,
          'pricing_breakdown': pricingBreakdown.toJson(),
          'use_wallet': useWallet,
        },
      );
      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null && success.data['booking'] != null) {
            final int bookingId = success.data['booking']['id'];
            final String? razorpayOrderId = success.data['razorpay_order']?['id'];
            debugPrint('Booking ID: $bookingId, Razorpay Order ID: $razorpayOrderId');
            return Right({
              'booking_id': bookingId,
              'razorpay_order_id': razorpayOrderId,
            });
          } else {
            return const Left(
                Failure('No booking data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while booking package: $e', 500));
    }
  }

  @override
  Future<Either<Failure, List<BookingModel>>> fetchAllPackageBookings(
      int packageId) async {
    try {
      final res = await supabaseDatabase
          .from('bookings')
          .select('*, service:service_id(*), address:address_id(*)')
          .eq('package_booking_id', packageId)
          .order('created_at', ascending: false);

      final bookings = (res as List)
          .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
          .toList();

      return Right(bookings);
    } catch (e) {
      return Left(Failure("Error fetching package bookings: $e", 500));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getAvailableServicesForPackage({
    required int packageBookingId,
    required int packageId,
    required int categoryId,
  }) async {
    try {
      final response = await httpService.post(
        url: '/get_available_services_for_package',
        data: {
          'package_booking_id': packageBookingId,
          'package_id': packageId,
          'category_id': categoryId,
        },
      );

      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');

          if (success.data != null && success.data['services'] != null) {
            try {
              final List<dynamic> servicesJson = success.data['services'];
              final List<ServiceModel> services = servicesJson
                  .map((serviceJson) => ServiceModel.fromJson(serviceJson))
                  .toList();

              debugPrint('Parsed ${services.length} services');
              return Right(services);
            } catch (parseError) {
              debugPrint('Parse Error: $parseError');
              return Left(
                  Failure('Failed to parse services data: $parseError', 500));
            }
          } else {
            return const Left(
                Failure('No services data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint('Exception in getPackageServices: $e');
      return Left(
          Failure('Exception occurred while fetching services: $e', 500));
    }
  }

  //OTP verification and addons after booking=============================================================

  // @override
  // Stream<BookingOtp?> streamBookingOtp({
  //   required int bookingId,
  //   required String action,
  //   String? status,
  // }) {
  //   return supabaseDatabase
  //       .from('booking_otp')
  //       .stream(primaryKey: ['id']).map((rows) {
  //     final filtered = rows
  //         .where((row) =>
  //             row['booking_id'] == bookingId &&
  //             row['action'] == action &&
  //             (status == null || row['status'] == status))
  //         .toList();
  //     if (filtered.isEmpty) return null;
  //     return BookingOtp.fromJson(filtered.first);
  //   });
  // }

  @override
  Stream<BookingOtp?> streamBookingOtp({
    required int bookingId,
    required String action,
    String? status,
  }) {
    return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
      try {
        var query = supabaseDatabase
            .from('booking_otp')
            .select()
            .eq('booking_id', bookingId)
            .eq('action', action);
            
        if (status != null && status.isNotEmpty) {
          query = query.eq('status', status);
        }
        
        final response = await query
            .order('created_at', ascending: false)
            .limit(1)
            .single();
            
        if (response == null) {
          return null;
        }
        
        final otp = BookingOtp.fromJson(response);
        return otp;
      } catch (e) {
        return null;
      }
    }).distinct();
  }

  @override
  Stream<List<UserBookingAction>> streamUserActionsBooking({
    required int bookingId,
  }) {
    return supabaseDatabase
        .from('user_actions_booking')
        .stream(primaryKey: ['id'])
        .eq('booking_id', bookingId)
        .map((data) =>
            data.map((action) => UserBookingAction.fromJson(action)).toList()
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  // @override
  // Stream<List<BookingAddon>> streamBookingAddons({
  //   required int bookingId,
  // }) {
  //   return supabaseDatabase
  //       .from('booking_addons')
  //       .stream(primaryKey: ['id'])
  //       .eq('booking_id', bookingId)
  //       .map((data) =>
  //       data
  //           .map((addon) => BookingAddon.fromJson(addon))
  //           .toList());
  // }

  @override
  Stream<List<BookingAddon>> streamBookingAddons({
    required int bookingId,
  }) {
    return Stream.periodic(const Duration(seconds: 2), (_) => bookingId)
        .asyncMap((id) async {
      try {
        final response = await supabaseDatabase
            .from('booking_addons')
            .select('*, addon:addons(*)')
            .eq('booking_id', id)
            .eq('status', 'pending');

        return response.map((addon) => BookingAddon.fromJson(addon)).toList();
      } catch (e) {
        print('Error in streamBookingAddons: $e');
        return <BookingAddon>[];
      }
    }).distinct();
  }

  @override
  Future<Either<Failure, PostBookingAddonsPricingModel>> getPricingApi({
    required int bookingId,
  }) async {
    try {
      final requestBody = {
        'booking_id': bookingId,
      };

      final response = await httpService.post(
        url: '/get_booking_pricing_breakdown',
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
            final pricingModel =
                PostBookingAddonsPricingModel.fromJson(success.data);
            debugPrint('Parsed pricing breakdown successfully');
            return Right(pricingModel);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(
          Failure('Exception occurred while fetching addons pricing: $e', 500));
    }
  }

  @override
  Future<Either<Failure, String>> updateBooking({
    required int bookingId,
  }) async {
    try {
      final requestBody = {
        'type': 'COMPLETE_ADDON_PURCHASE',
        'booking_id': bookingId,
      };

      final response = await httpService.post(
        url: '/update_booking',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null && success.data['success'] == true) {
            final message =
                success.data['message'] ?? 'Update completed successfully';
            debugPrint('Booking updated successfully');
            return Right(message);
          } else {
            final errorMessage = success.data?['message'] ?? 'Update failed';
            return Left(Failure(errorMessage, 500));
          }
        },
      );
    } catch (e) {
      return Left(
          Failure('Exception occurred while updating booking: $e', 500));
    }
  }

  @override
  Future<Either<Failure, BookingCancellationResponse>> cancelBookingApi({
    required int bookingId,
  }) async {
    try {
      final response = await httpService.post(
        url: '/cancel_booking',
        data: {'booking_id': bookingId},
      );
      return response.fold(
        (failure) => Left(failure),
        (success) {
          if (success.data['error'] != null) {
            return Left(Failure(success.data['error'], 400));
          }
          final cancellationResponse =
              BookingCancellationResponse.fromJson(success.data);
          return Right(cancellationResponse);
        },
      );
    } catch (e) {
      return Left(Failure('Failed to cancel booking: $e', 500));
    }
  }

  @override
  Future<Either<Failure, BookingRescheduleResponse>> rescheduleBookingApi({
    required int bookingId,
    required DateTime newScheduleSlot,
  }) async {
    try {
      final response = await httpService.post(
        url: '/reschedule_booking',
        data: {
          'booking_id': bookingId,
          'new_schedule_slot': AppUtils.formatScheduleSlot(newScheduleSlot),
        },
      );

      return response.fold(
        (failure) => Left(failure),
        (success) {
          // Handle error responses that come with 200 status but contain error field
          if (success.data['error'] != null) {
            return Left(Failure(success.data['error'], 400));
          }
          final rescheduleResponse =
              BookingRescheduleResponse.fromJson(success.data);
          return Right(rescheduleResponse);
        },
      );
    } catch (e) {
      return Left(Failure('Failed to reschedule booking: $e', 500));
    }
  }

  @override
  Future<Either<Failure, ServiceModel>> fetchServiceById(int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('services')
          .select()
          .eq('id', serviceId)
          .single();

      final service = ServiceModel.fromJson(response);
      return Right(service);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> initiateAddonPaymentApi({
    required int bookingId,
    required bool useWallet,
  }) async {
    try {
      final requestBody = {
        'booking_id': bookingId,
        'use_wallet': useWallet,
      };
      debugPrint("Request Body: $requestBody");

      final response = await httpService.post(
        url: '/initiate_addon_payment',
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
            final razorpayOrder = success.data['razorpay_order'];
            final amount = success.data['amount'];
            final message = success.data['message'];

            return Right({
              'razorpay_order_id': razorpayOrder?['id'],
              'amount': amount,
            });
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during addon payment initiation: $e', 500));
    }
  }


  @override
  Future<Either<Failure, Map<String, dynamic>>> finalPaymentApi({
    required int bookingId,
    required bool useWallet,
  }) async {
    try {
      final requestBody = {
        'booking_id': bookingId,
        'use_wallet': useWallet,
      };
      debugPrint("Request Body: $requestBody");

      final response = await httpService.post(
        url: '/initiate_final_booking_payment',
        data: requestBody,
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          
          // Special handling for 400 response that contains successful data
          // This happens when payment is already created
          if (failure.errorCode == 400) {
            try {
              // Try to extract response data from the failure message
              // The failure message might contain the response body
              final failureMessage = failure.message ?? '';
              
              // Look for JSON data in the failure message
              if (failureMessage.contains('{') && failureMessage.contains('}')) {
                final startIndex = failureMessage.indexOf('{');
                final endIndex = failureMessage.lastIndexOf('}');
                
                if (startIndex != -1 && endIndex != -1) {
                  final jsonString = failureMessage.substring(startIndex, endIndex + 1);
                  final responseData = json.decode(jsonString) as Map<String, dynamic>;
                  
                  // Check if this is a successful response despite 400 status
                  if (responseData['success'] == true) {
                    debugPrint('Extracted successful data from 400 response: $responseData');
                    
                    final successStatus = responseData['success'] ?? false;
                    final message = responseData['data'] ?? responseData['message'] ?? '';
                    final order = responseData['order'];
                    final amount = responseData['amount'];
                    final paymentMethod = responseData['payment_method'];

                    return Right({
                      'success': successStatus,
                      'data': message,
                      'order': order,
                      'amount': amount,
                      'payment_method': paymentMethod,
                    });
                  }
                }
              }
            } catch (parseError) {
              debugPrint('Error parsing 400 response data: $parseError');
            }
          }
          
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            // Handle the actual API response format
            final successStatus = success.data['success'] ?? false;
            final message = success.data['data'] ?? success.data['message'] ?? '';
            final order = success.data['order'];
            final amount = success.data['amount'];
            final paymentMethod = success.data['payment_method'];

            return Right({
              'success': successStatus,
              'data': message,
              'order': order,
              'amount': amount,
              'payment_method': paymentMethod,
            });
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during final payment: $e', 500));
    }
  }

  @override
  Stream<Map<String, dynamic>?> streamAddonsStatus(int bookingId) {
    // Use a polling approach to check payment status every 2 seconds
    return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
      try {
        // Get all addon payments for this booking
        final data = await supabaseDatabase
            .from('payments')
            .select()
            .eq('ref_id', bookingId)
            .eq('payment_for', 'post_booking_addons')
            .order('created_at', ascending: false);
        
        if (data == null || (data is List && data.isEmpty)) {
          return null;
        }
        // First check if there are any pending payments (status = 'created')
        for (final payment in data) {
          if (payment['status'] == 'created') {
            debugPrint('Found pending addon payment with status: created for booking: $bookingId');
            return payment;
          }
        }
        // If no pending payments, return the latest captured payment
        final paymentData = data.first;
        debugPrint('All addon payments completed. Latest status: ${paymentData['status']} for booking: $bookingId');
        return paymentData;
      } catch (e) {
        debugPrint('Error in streamAddonsStatus: $e');
        return null;
      }
    });
  }

  @override
  Future<Either<Failure, SlotAvailabilityResponse>> getTaskmanAvailability({
    required String pincode,
    required String date,
    required List<int> serviceIds,
    required String timezone,
  }) async {
    try {
      final requestBody = {
        'pincode': pincode,
        'date': date,
        'service_ids': serviceIds,
        'timezone': timezone,
      };

      debugPrint("Taskman availability request: $requestBody");

      final response = await httpService.post(
        url: '/get_taskman_availability',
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
            final slotAvailabilityResponse = SlotAvailabilityResponse.fromJson(success.data);
            debugPrint('Parsed slot availability successfully');
            return Right(slotAvailabilityResponse);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while fetching taskman availability: $e', 500));
    }
  }

  @override
  Future<Either<Failure, CouponResponse>> getCouponsForBooking({
    required String bookingType,
    required Map<String, dynamic> breakdown,
    required List<int> serviceIds,
    required List<int> categoryIds,
  }) async {
    try {
      final requestBody = {
        'booking_type': bookingType,
        'breakdown': breakdown,
        'service_ids': serviceIds,
        'category_ids': categoryIds,
      };

      debugPrint("Get coupons request: $requestBody");

      final response = await httpService.post(
        url: '/get_coupons_for_booking',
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
            final couponResponse = CouponResponse.fromJson(success.data);
            debugPrint('Parsed ${couponResponse.count} coupons successfully');
            return Right(couponResponse);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while fetching coupons: $e', 500));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getBestSellingServices() async {
    try {
      final response = await httpService.get(
         '/get_best_selling_services',
      );
      return response.fold(
            (failure) {
          return Left(failure);
        },
            (success) {
          if (success.data != null && success.data is List) {
            final services = (success.data as List)
                .map((json) => ServiceModel.fromJson(json))
                .toList();

            return Right(services);
          } else {
            return const Left(Failure('No services data in response', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred: $e', 500));
    }
  }
}
