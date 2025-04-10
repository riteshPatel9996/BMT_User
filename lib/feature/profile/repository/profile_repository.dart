import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/profile/repository/supabase_profile_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/failure.dart';
import '../../user/model/address_model.dart';

final profileRepositoryProvider = Provider(
  (ref) => SupabaseProfileRepository(ref, ref.watch(supabaseDatabaseProvider)),
);

abstract class ProfileRepository {

  Future<void> saveAddress(AddressModel address);

  Future<Either<Failure, List<AddressModel>>> fetchAddress(String userId);

  Future<void> updateAddress(AddressModel address);

  Future<void> deleteAddress(String userId, String addressId);

}
