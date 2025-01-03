import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final checkUserNameProvider =
    FutureProvider.family.autoDispose<bool, String>((ref, userName) async {
  final res = await ref
      .read(userRepositoryProvider)
      .checkUserNameisAvaialbaleOrNot(userName);
  return res.fold((l) => throw l, (r) {
    return r;
  });
});
