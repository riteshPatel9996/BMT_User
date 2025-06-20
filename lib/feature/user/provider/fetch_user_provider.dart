import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../model/user_model.dart';

final fetchCurrentUserProvider = FutureProvider<UserModel>((ref) async {
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  if (userId == null) throw Exception('User ID not found in prefs');
  print('userId: $userId');
  final repository = ref.watch(userRepositoryProvider);
  final result = await repository.fetchUserDetails(userId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (user) => user,
  );
});
