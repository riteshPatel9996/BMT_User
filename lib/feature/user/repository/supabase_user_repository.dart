import 'dart:io';
import 'dart:math';

import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class SupabaseUserRepository implements UserRepository {
  SupabaseUserRepository(
      {required this.supabaseDatabase, required this.supabaseStorage});
  final SupabaseClient supabaseDatabase;
  final SupabaseStorageClient supabaseStorage;
  @override
  Future<Either<Failure, void>> saveUser(UserModel user) async {
    try {
      final res = await supabaseDatabase.from('users').insert(user.toMap());
      return Right('');
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, String>> uploadProfileImage(File file) async {
    try {
      final imagePath = 'profile_images/${Uuid().v4().toString()}';
      final res = await supabaseStorage
          .from('user_profile_image')
          .upload(imagePath, file);
      final dowonloadableUrl =
          supabaseStorage.from('user_profile_image').getPublicUrl(imagePath);
      return Right(dowonloadableUrl);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, void>> editUser(UserModel user) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .update(user.toMap())
          .eq('user_id', user.id);
      return Right('');
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, UserModel>> fetchUserDetails(String phoneNumber) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .select()
          .eq('phone', phoneNumber)
          .single();
      final user = UserModel.fromMap(res);
      return Right(user);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  Future<String?> createUserName(String firstName) async {
    // String username = AppUtils.generateUsername(firstName);
    String username = '';
    if (await isUsernameAvailable(username) == false) {
      return username;
    }
    await createUserName(firstName);
  }

  Future<bool> isUsernameAvailable(String username) async {
    final res = await checkUserNameisAvaialbaleOrNot(username);
    return res.fold((l) => throw l, (r) {
      return r;
    });
  }

  @override
  Future<Either<Failure, UserModel>> fetchUserDetailsUsingUserName(
      String userName) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .select()
          .eq('user_name', userName)
          .single();
      print(res);
      print(res);
      final user = UserModel.fromMap(res);
      return Right(user);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, bool>> checkUserNameisAvaialbaleOrNot(
      String userName) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .select('userName')
          .eq('userName', userName);
      if (res.isEmpty) {
        return Right(false);
      }
      return Right(true);
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }

  @override
  Future<Either<Failure, bool>> checkEmailIsRegisteredOrNot(
      String email) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .select('email')
          .eq('email', email);
      if (res.isEmpty) {
        return Right(false);
      }
      return Right(true);
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }

  @override
  Future<Either<Failure, bool>> checkPhoneIsRegisteredOrNot(
      String phoneNumber) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .select('phone')
          .eq('phone', phoneNumber);
      if (res.isEmpty) {
        return Right(false);
      }
      return Right(true);
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }

  @override
  Future<Either<Failure, void>> updatePhone(
      String phoneNumber, String userId) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .update({'phone_number': phoneNumber}).eq('user_id', userId);
      return Right('');
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }

  @override
  Future<Either<Failure, void>> updateEmail(String email, String userId) async {
    try {
      final res = await supabaseDatabase
          .from('users')
          .update({'email': email}).eq('user_id', userId);
      return Right('');
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }

  // @override
  // Future<Either<Failure, void>> addAddress(AddressModel address) async {
  //   try {
  //     final res =
  //         await supabaseDatabase.from('addresses').insert(address.toMap());
  //     return Right('');
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  // @override
  // Future<Either<Failure, List<AddressModel>>> fetchAddresses(
  //     String userId) async {
  //   try {
  //     final res = await supabaseDatabase
  //         .from('addresses')
  //         .select('*')
  //         .eq('created_by', userId);
  //     final addresses = res.map((e) => AddressModel.fromMap(e)).toList();
  //     return Right(addresses);
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  // @override
  // Future<Either<Failure, void>> deleteAddress(String addressId) async {
  //   try {
  //     final res = await supabaseDatabase
  //         .from('addresses')
  //         .delete()
  //         .eq("address_id", addressId);
  //     return Right('');
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  // @override
  // Future<Either<Failure, void>> editAddress(AddressModel address) async {
  //   try {
  //     final res = await supabaseDatabase
  //         .from('addresses')
  //         .update(address.toMap())
  //         .eq("address_id", address.addressId);
  //     return Right('');
  //   } catch (e) {
  //     return Left(Failure(e.toString(), 0));
  //   }
  // }

  Future<Either<Failure, List<String>>> generateAvailableUsernames(
      String firstName) async {
    try {
      List<String> availableUsernames = [];
      List<String> attempts = [];
      // Generate username variations
      attempts.add(firstName.toLowerCase());
      attempts.add('${firstName.toLowerCase()}${DateTime.now().year}');
      attempts.add('${firstName.toLowerCase()}${Random().nextInt(999)}');
      attempts.add('${firstName.toLowerCase()}_${Random().nextInt(99)}');
      attempts.add('${firstName.toLowerCase()}${Random().nextInt(9999)}');

      // Check availability for each attempt
      for (String username in attempts) {
        final isAvailable = await checkUserNameisAvaialbaleOrNot(username);
        await isAvailable.fold(
          (failure) => throw failure,
          (isUsed) {
            if (!isUsed) {
              availableUsernames.add(username);
            }
          },
        );

        // If we found 5 available usernames, return them
        if (availableUsernames.length >= 5) {
          break;
        }
      }

      // If we don't have enough usernames, generate more with random numbers
      while (availableUsernames.length < 5) {
        String newUsername ='${firstName.toLowerCase()}${Random().nextInt(99999)}';
        final isAvailable = await checkUserNameisAvaialbaleOrNot(newUsername);
        await isAvailable.fold(
          (failure) => throw failure,
          (isUsed) {
            if (!isUsed) {
              availableUsernames.add(newUsername);
            }
          },
        );
      }

      return Right(availableUsernames);
    } catch (e) {
      return Left(Failure(e.toString(), e.hashCode));
    }
  }
}
