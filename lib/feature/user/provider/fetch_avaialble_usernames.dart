import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchAvaialbleUsernamesProvider = FutureProvider.family
    .autoDispose<List<String>, String>((ref, firstName) async {
  final res = await ref
      .read(userRepositoryProvider)
      .generateAvailableUsernames(firstName);
  return res.fold((l) => [], (r) => r);
});
