import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/profile/model/cancel_boking_model.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/multiservice_booking.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_note_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/models/slot_availability_model.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:bookmytask/feature/task/repositories/supabase_task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/model/post_booking_addons_pricing_model.dart';
import '../../profile/model/booking_otp.dart';
import '../../profile/model/reschedule_booking_model.dart';
import '../../profile/model/user_action_booking.dart';
import '../../profile/model/booking_addon.dart';
import '../models/service_banner_image_model.dart';
import '../models/service_paragraph_model.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(
    supabaseDatabase: ref.watch(supabaseDatabaseProvider),
    httpService: ref.watch(httpServiceProvider)
  );
});

abstract class TaskRepository {
  Future<Either<Failure, List<TagModel>>> getTags();
  // Future<Either<Failure, List<ServiceModel>>> getServices(int categoryId);
  // Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
  //     int categoryId, int tagId);
  Future<Either<Failure, int>> getServiceIdByPackageId(int packageId);
  Future<Either<Failure, QuestionModel>> getInitialQuestion(int serviceId);
  Future<Either<Failure, List<OptionModel>>> getQuestionOptions(int questionId,String userId, bool isPackage);
  Future<Either<Failure, List<QuestionModel>>> getNextQuestions(
      int serviceId,
      int parentQuestionId,
      int parentOptionId,
      );
  Future<Either<Failure, ServiceModel>> getServiceById(int serviceId);
  Future<Either<Failure, ServiceModel>> getPackageById(int packageId);
  Future<Either<Failure, List<ServiceBannerImageModel>>> fetchServiceBannerImg(
      int serviceId);
  Future<Either<Failure, List<ServiceParagraphModel>>> fetchServiceParagraph(
      int serviceId);
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList(int serviceId);
  Future<Either<Failure, List<ServiceNoteModel>>> fetchServiceNotes(
      int serviceId);
  Future<Either<Failure, List<ServiceProcedureStepModel>>> fetchProcedureSteps(
      int serviceId);

  // Future<Either<Failure, List<AddOnModel>>> fetchAddons(int serviceId,String userId);
  Future<Either<Failure, BookingModel>> fetchBookingById(int bookingId);
  Future<Either<Failure, UserPackage>> fetchPackageBookingById(int bookingId);
  Future<Either<Failure, List<FaqModel>>> fetchFAQById(int serviceId);

  Future<Either<Failure, BreakDownPrice>> getBreakdownPrice(
      String serviceId, List<Map<String, dynamic>>? addons, String? optionId, String? type, {String? packageId});

  Future<Either<Failure, BreakDownPrice>> getMultiServiceBreakdownPrice(
      Map<String, dynamic> apiData);

  Future<Either<Failure, Map<String, dynamic>>> addBookingApi({
    BookingModel? booking,
  });

  Future<Either<Failure, Map<String, dynamic>>> addMultipleServiceBookingApi({
    required MultipleServiceBookingModel booking,
  });

  Future<Either<Failure, List<BookingModel>>> fetchAllServiceBookings();

  Future<Either<Failure, List<ServiceModel>>> getServicesAndPackagesApi({
    required int categoryId,
    required int? tagId,
  });

  Future<Either<Failure, Map<String, dynamic>>> bookPackageApi({
    required int packageId,
    int? selectedServiceOptionId,
    required BreakDownPrice pricingBreakdown,
    required bool useWallet,
  });

  Future<Either<Failure, List<BookingModel>>> fetchAllPackageBookings(int packageId);

  Future<Either<Failure, List<ServiceModel>>> getAvailableServicesForPackage({
    required int packageBookingId,
    required int packageId,
    required int categoryId,
  });

  // Stream-based methods for real-time updates
  Stream<BookingOtp?> streamBookingOtp({
    required int bookingId,
    required String action,
     String status,
  });

  Stream<List<UserBookingAction>> streamUserActionsBooking({
    required int bookingId,
  });

  Stream<List<BookingAddon>> streamBookingAddons({
    required int bookingId,
  });

  Future<Either<Failure, PostBookingAddonsPricingModel>> getPricingApi({
    required int bookingId,
  });

  Future<Either<Failure, String>> updateBooking({
    required int bookingId,
  });

  Future<Either<Failure, BookingCancellationResponse>> cancelBookingApi({
    required int bookingId,
  });

  Future<Either<Failure, BookingRescheduleResponse>> rescheduleBookingApi({
    required int bookingId,
    required DateTime newScheduleSlot,
  });

  Future<Either<Failure, ServiceModel>> fetchServiceById(int serviceId);

  Future<Either<Failure, Map<String, dynamic>>> initiateAddonPaymentApi({
    required int bookingId,
    required bool useWallet,
  });

  Future<Either<Failure, Map<String, dynamic>>> finalPaymentApi({
    required int bookingId,
    required bool useWallet,
  });

  Stream<Map<String, dynamic>?> streamAddonsStatus(int bookingId);

  Future<Either<Failure, SlotAvailabilityResponse>> getTaskmanAvailability({
    required String pincode,
    required String date,
    required List<int> serviceIds,
    required String timezone,
  });

  Future<Either<Failure, CouponResponse>> getCouponsForBooking({
    required String bookingType,
    required Map<String, dynamic> breakdown,
    required List<int> serviceIds,
    required List<int> categoryIds,
  });

  Future<Either<Failure, List<ServiceModel>>> getBestSellingServices();
}