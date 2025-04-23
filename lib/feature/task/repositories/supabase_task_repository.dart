import 'dart:convert';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:http/http.dart' as http;
import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/faq_model.dart';
import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_note_model.dart';
import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String userId = '61d4d16b-ad05-447d-8c39-bec8a94d94f4';

class TaskRepositoryImpl implements TaskRepository {
  final SupabaseClient supabaseDatabase;

  TaskRepositoryImpl({required this.supabaseDatabase});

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

  @override
  Future<Either<Failure, List<ServiceModel>>> getServices(
      int categoryId) async {
    print("Getting services for $categoryId");
    try {
      final response = await supabaseDatabase.rpc('get_services',
          params: {'_user_id': userId, '_category_id': categoryId});
      final services = (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();

      return Right(services);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
      int categoryId, int tagId) async {
    try {
      final response = await supabaseDatabase.rpc('get_services', params: {
        '_user_id': userId,
        '_category_id': categoryId,
        '_tag_id': tagId,
      });

      final services = (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();

      return Right(services);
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
  Future<Either<Failure, List<AddOnModel>>> fetchAddons(int serviceId) async {
    try {
      final response = await supabaseDatabase
          .rpc('get_addons', params: {'_user_id': userId})
          .eq('service_id', serviceId)
          .select()
          .order('created_at', ascending: false);

      final addOns =
          response.map<AddOnModel>((e) => AddOnModel.fromMap(e)).toList();
      return Right(addOns);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  // @override
  // Future<Either<Failure, int>> addBooking(BookingModel booking) async {
  //   try {
  //     final res = await supabaseDatabase
  //         .from('bookings')
  //         .insert(booking.toJson())
  //         .select()
  //         .single();
  //
  //     return Right(res['id']);
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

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
  Future<Either<Failure, FaqModel>> fetchFAQById(int serviceId) async {
    try {
      final res = await supabaseDatabase
          .from('service_faq')
          .select()
          .eq('service_id', serviceId)
          .single();

      final faq = FaqModel.fromJson(res);
      return Right(faq);
    } catch (e) {
      if (e.toString().contains('Row not found')) {
        return const Left(Failure("faq not found", 404));
      }
      return Left(Failure("Error fetching booking: $e", 500));
    }
  }

  @override
  Future<Either<Failure, BreakDownPrice>> getBreakdownPrice(
      String serviceId, List<String>? addonIds, String? optionId) async {
    try {
      final url = Uri.parse(
          'https://jpjifftizbzffttvvdlo.supabase.co/functions/v1/get_pricing_breakdown');
      final jwt = Supabase.instance.client.auth.currentSession?.accessToken;
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
        body: jsonEncode({
          "service_id": serviceId,
          "option_id": optionId,
          "addon_ids": addonIds
        }),
      );
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        final breakdown = BreakDownPrice.fromJson(jsonData['breakdown']);
        return Right(breakdown);
      } else {
        return Left(Failure('Error: ${response.statusCode} - ${response.body}',
            response.statusCode));
      }
    } catch (e) {
      return Left(Failure('Exception occurred: $e', 500));
    }
  }


  /// Function to book a service through the API
  @override
  Future<Either<Failure, BookingModel>> addBookingApi({
    BookingModel? booking,
  }) async {
    try {
      final url = Uri.parse('https://jpjifftizbzffttvvdlo.supabase.co/functions/v1/book_service');
      final jwt = Supabase.instance.client.auth.currentSession?.accessToken;

      final requestBody = {
        'service_id': booking?.serviceId,
        'note': booking?.note,
        'name': booking?.name,
        'phone': booking?.phone,
        'address_id': booking?.addressId,
        'schedule_slot': booking?.scheduleSlot?.toUtc().toIso8601String(),
        'breakdown': booking?.pricingBreakdown.toJson(),
        'question_option_id': booking?.questionOptionId,
      };

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
        body: jsonEncode(requestBody),
      );
      print("requestBody ::::: $requestBody");
      print("response ::::: $response");
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return Right(BookingModel.fromJson(jsonData['booking'] ?? jsonData));
      } else {
        return Left(Failure('Error: ${response.statusCode} - ${response.body}', response.statusCode));
      }
    } catch (e) {
      return Left(Failure('Exception occurred during booking: $e', 500));
    }
  }
}
