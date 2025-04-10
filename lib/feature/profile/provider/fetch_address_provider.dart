import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';


final addressProvider = FutureProvider<List<AddressModel>>((ref) async {
  final userId = ref.read(sharedPrefsProvider).getString(PrefKeys.userId);
  final result = await ref.watch(profileRepositoryProvider).fetchAddress(userId ?? "");
  return result.fold(
        (failure) {
      throw Exception(failure.message);
    },
        (addresses) => addresses,
  );
});
