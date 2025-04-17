import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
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

  @override
  Future<Either<Failure, int>> addBooking(BookingModel booking) async {
    try {
      final res = await supabaseDatabase
          .from('bookings')
          .insert(booking.toJson())
          .select()
          .single();

      return Right(res['id']);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, BookingModel>> fetchBookingById(
      int bookingId) async {
    try {
      print("Fetching booking with ID: $bookingId");
      
      final res = await supabaseDatabase
          .from('bookings')
          .select('*, service:service_id(*), address:address_id(*)')
          .eq('id', bookingId)
          .single();
      
      if (res == null) {
        print("No booking found with ID: $bookingId");
        return Left(Failure("Booking not found", 404));
      }
      
      try {
        // Log keys for debugging
        print("Booking data keys: ${res.keys.toList()}");
        if (res.containsKey('service')) {
          print("Service data present");
        } else {
          print("Service data missing");
        }
        
        if (res.containsKey('address')) {
          print("Address data present");
        } else {
          print("Address data missing");
        }
        
        final booking = BookingModel.fromJson(res);
        return Right(booking);
      } catch (parseError) {
        print("Error parsing booking data: $parseError");
        print("Raw booking data: $res");
        return Left(Failure("Error parsing booking data: $parseError", 500));
      }
    } catch (e) {
      print("Error fetching booking: $e");
      return Left(Failure(e.toString(), 0));
    }
  }

  // select * from get_addons('61d4d16b-ad05-447d-8c39-bec8a94d94f4') where service_id = 12
}
