import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/cart_model.dart';

final fetchCartProvider = FutureProvider<CartResponseModel>((ref) async {
  final result = await ref.watch(cartRepositoryProvider).getCart();
  return result.fold(
    (f) {
      throw Exception(f.message);
    },
    (r) => r,
  );
});
