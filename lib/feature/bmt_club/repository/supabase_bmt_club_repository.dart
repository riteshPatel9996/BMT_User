import 'dart:async';
import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/subscription_offer.dart';
import 'bmt_club_repository.dart';
import 'package:flutter/foundation.dart';

class ClubRepositoryImpl implements ClubRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  ClubRepositoryImpl({required this.httpService,required this.supabaseDatabase});


  @override
  Future<Either<Failure, List<PlanMetadataModel>>> getPlanMetadata() async {
    try {
      final response = await supabaseDatabase
          .from('plan_metadata')
          .select();

      if (response == null) {
        return const Left(Failure('No data received from database', 500));
      }
      
      if (response is List && response.isEmpty) {
        return const Left(Failure('No plans found in database', 404));
      }

      final planMetadata = response
          .map((plan) => PlanMetadataModel.fromJson(plan))
          .toList();

      return Right(planMetadata);
    } catch (e) {
      return Left(Failure('Failed to fetch plan metadata: $e', 500));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> purchaseMembership({
    required int planId,
  }) async {
    try {
      final requestBody = {
        'plan_id': planId,
      };

      final response = await httpService.post(
        url: '/purchase_membership',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          return Left(failure);
        },
        (success) {
          if (success.data != null) {
            return Right(success.data);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during membership purchase: $e', 500));
    }
  }

  @override
  Stream<Map<String, dynamic>?> streamMembershipPaymentStatus() {
    // Use a polling approach to check payment status every 2 seconds
    return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
      try {
        final userId = supabaseDatabase.auth.currentUser?.id;
        if (userId == null) return null;

        final data = await supabaseDatabase
            .from('payments')
            .select()
            .eq('user_id', userId)
            .eq('payment_for', 'membership')
            .order('created_at', ascending: false)
            .limit(1);
        
        if (data == null || (data is List && data.isEmpty)) {
          return null;
        }

        final paymentData = data.first;
        return paymentData;
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<Either<Failure, UserDetailsModel>> getUserDetails() async {
    try {
      final response = await httpService.get(
        '/get_user',
      );

      return response.fold(
        (failure) {
          return Left(failure);
        },
        (success) {
          if (success.data != null) {
            try {
              final user = UserDetailsModel.fromJson(success.data);
              return Right(user);
            } catch (parseError) {
              return Left(Failure('Failed to parse user data: $parseError', 500));
            }
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while fetching user details: $e', 500));
    }
  }
}