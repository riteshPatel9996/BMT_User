import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/bmt_club/repository/supabase_bmt_club_repository.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/subscription_offer.dart';

final clubRepositoryProvider = Provider<ClubRepository>((ref) {
  return ClubRepositoryImpl(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      httpService: ref.watch(httpServiceProvider)  );
});

abstract class ClubRepository {

  Future<Either<Failure, List<PlanMetadataModel>>> getPlanMetadata();
  
  Future<Either<Failure, Map<String, dynamic>>> purchaseMembership({
    required int planId,
  });

  /// Stream membership payment status for monitoring
  Stream<Map<String, dynamic>?> streamMembershipPaymentStatus();
  
  /// Get current user details including membership information
  Future<Either<Failure, UserDetailsModel>> getUserDetails();
}