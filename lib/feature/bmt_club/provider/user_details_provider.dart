import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/bmt_club/repository/bmt_club_repository.dart';
import 'package:bookmytask/feature/user/model/user_model_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/provider/supbase_provider.dart';

final userDetailsProvider = FutureProvider.autoDispose<UserDetailsModel?>((ref) async {
  final session = ref.watch(supabaseAuthProvider).currentSession;
  if (session == null) {
    return null;
  }
  final repository = ref.watch(clubRepositoryProvider);
  final result = await repository.getUserDetails();
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (user) => user,
  );
}); 