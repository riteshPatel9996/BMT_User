import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/profile/model/cancel_boking_model.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../task/models/booking_model.dart';
import '../../task/models/faq_model.dart';
import '../model/service_booking_model.dart';
import '../model/rating_model.dart';

class SupabaseProfileRepository implements ProfileRepository {
  final Ref ref;

  SupabaseProfileRepository(this.ref, this.supabase);

  final SupabaseClient supabase;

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

  @override
  Future<Either<Failure, List<UserPackage>>> getUserPackageBookings(
      String userId) async {
    try {
      final response = await supabase.rpc('get_user_package_bookings',
        params: {'_user_id': userId},
      );
      final userPackages = (response as List)
          .map((json) => UserPackage.fromJson(json))
          .toList();
      userPackages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
      for (var package in userPackages) {
        print("Package::::::: ${package.toJson()}");
      }
      return Right(userPackages);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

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
  Future<Either<Failure, List<ServiceBookingModel>>> fetchServicesBookings(int? packageId,
      String userId) async {
    try {
      final response = await supabase
          .rpc('get_user_service_bookings', params: {'_user_id': userId, '_package_booking_id': packageId})
          .select();
      final bookings = response.map<ServiceBookingModel>((e) => ServiceBookingModel.fromJson(e)).toList();
      bookings.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

      return Right(bookings);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<void> addRating(RatingModel rating) async {
    try {
      await supabase.from('booking_ratings').insert(rating.toJson());
    } catch (e) {
      throw Failure(e.toString(), 0);
    }
  }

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

}
