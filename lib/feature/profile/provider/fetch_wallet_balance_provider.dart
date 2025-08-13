import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';

final walletBalanceProvider = FutureProvider<WalletModel>((ref) async {
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  print("wallet balance $userId");
  final result = await ref.watch(profileRepositoryProvider).fetchWalletBalanceById(userId ?? "");
  return result.fold(
        (failure) {
      throw Exception(failure.message);
    },
        (balance) => balance,
  );
}); 