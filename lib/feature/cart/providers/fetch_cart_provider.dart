import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/provider/supbase_provider.dart';
import '../model/cart_model.dart';

final fetchCartProvider = FutureProvider<CartResponseModel>((ref) async {
  final session = ref.watch(supabaseAuthProvider).currentSession;

  // Return empty cart for guest users
  if (session == null) {
    return CartResponseModel();
  }

  final result = await ref.read(cartRepositoryProvider).getCart();
  return result.fold(
    (f) {
      throw Exception(f.message);
    },
    (r) => r,
  );
});
