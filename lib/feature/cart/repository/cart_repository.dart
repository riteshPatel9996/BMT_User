import 'package:bookmytask/feature/cart/repository/supabase_cart_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/failure.dart';
import '../../../core/provider/supabase_database_provider.dart';
import '../../../core/services/http/http_service_provider.dart';
import '../model/add_cart_item_model.dart';
import '../model/cart_model.dart';

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return SupabaseCartRepository(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      httpService: ref.watch(httpServiceProvider));
});

abstract class CartRepository {
  Future<Either<Failure, CartResponseModel>> cartOperationApi({
    required CartOperationRequest request,
  });

  Future<Either<Failure, CartResponseModel>> addServiceToCart({
    required int serviceId,
    int? questionOptionId,
    SpecialOptionConfig? specialOptionConfig,
    List<InputAddon>? addons,
  });

  Future<Either<Failure, CartResponseModel>> addPackageToCart({
    required int packageId,
    List<InputAddon>? addons,
    int? selectedServiceOptionId,
  });

  Future<Either<Failure, CartResponseModel>> addPackageServiceToCart({
    required int packageBookingId,
    int? packageId,
    int? packageServiceId,
    int? selectedServiceOptionId,
    List<InputAddon>? addons,
  });

  Future<Either<Failure, CartResponseModel>> addAddonToCart({
    required InputAddon addon,
  });

  Future<Either<Failure, CartResponseModel>> removeAddonFromCart({
    required int addonId,
  });

  Future<Either<Failure, CartResponseModel>> updateAddonInCart({
    required InputAddon addon,
  });

  Future<Either<Failure, CartResponseModel>> removeServiceFromCart({
    required int serviceId,
  });
  Future<Either<Failure, CartResponseModel>> removeAllServiceFromCart();

  Future<Either<Failure, CartResponseModel>> getCart();

  Future<Either<Failure, CartResponseModel>> updateCartInfo({
    CartInfo? cartInfo,
  });

  Future<Either<Failure, CartResponseModel>> duplicatePackageBooking({
    required int packageBookingId,
  });

  Future<Either<Failure, CartResponseModel>> duplicateServiceBooking({
    required int bookingId,
  });
}
