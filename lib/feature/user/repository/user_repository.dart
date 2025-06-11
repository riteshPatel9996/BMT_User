import 'dart:io';

import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/core/provider/supabase_storage_provider.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/supabase_user_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return SupabaseUserRepository(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      supabaseStorage: ref.watch(supabaseStorageProvider));
});

abstract class UserRepository {

  Future<Either<Failure, UserModel>> fetchUserDetails(String userId);
  Future<Either<Failure, void>> editUser(UserModel user);

//pawan work below
  Future<Either<Failure, void>> saveUser(UserModel user);
  Future<Either<Failure, bool>> checkUserNameisAvaialbaleOrNot(String userName);
  // Future<Either<Failure, UserModel>> fetchUserDetails(String phoneNumber);
  Future<Either<Failure, UserModel>> fetchUserDetailsUsingUserName(String userName);
  Future<Either<Failure, bool>> checkEmailIsRegisteredOrNot(String email);
  Future<String?> createUserName(String firstName);
  Future<Either<Failure, bool>> checkPhoneIsRegisteredOrNot(String phoneNumber);
  Future<Either<Failure, String>> uploadProfileImage(File file);
  Future<Either<Failure, void>> updatePhone(String phoneNumber, String userId);
  Future<Either<Failure, void>> updateEmail(String email, String userId);
  Future<Either<Failure, void>> addAddress(AddressModel address);
  Future<Either<Failure, List<AddressModel>>> fetchAddresses(String userId);
  Future<Either<Failure, void>> editAddress(AddressModel address);
  Future<Either<Failure, void>> deleteAddress(String addressId);
  Future<Either<Failure, List<String>>> generateAvailableUsernames(
      String firstName);
}
