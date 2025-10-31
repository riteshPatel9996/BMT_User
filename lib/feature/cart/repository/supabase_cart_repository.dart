import 'package:bookmytask/feature/cart/repository/cart_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/exceptions/failure.dart';
import '../../../core/services/http/http_service.dart';
import '../model/add_cart_item_model.dart';
import '../model/cart_action_enum.dart';
import '../model/cart_model.dart';

class SupabaseCartRepository implements CartRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  SupabaseCartRepository(
      {required this.httpService, required this.supabaseDatabase});


  @override
  Future<Either<Failure, CartResponseModel>> cartOperationApi({
    required CartOperationRequest request,
  }) async {
    try {
      debugPrint('Cart Operation Request: ${request.toJson()}');

      final response = await httpService.post(
       url:  '/cart_operations',
        data: request.toMap(),
      );

      return response.fold(
            (failure) {
          debugPrint('🛒 Cart Operation API Error: ${failure.message}');
          debugPrint('🛒 Failure details: $failure');
          
          if (failure.message?.contains("Service already exists") == true ||
              failure.message?.contains("SERVICE_ALREADY_EXISTS") == true) {
            debugPrint('🛒 Detected "Service already exists" error - treating as success with cart data');
            
            try {
              return Left(failure);
            } catch (e) {
              debugPrint('🛒 Error parsing cart data from error response: $e');
              return Left(failure);
            }
          }
          
          return Left(failure);
        },
            (success) {
          debugPrint('🛒 Cart Operation API Response Data: ${success.data}');
          if (success.data != null) {
            final cartResponse = CartResponseModel.fromMap(success.data);
            return Right(cartResponse);
          } else {
            return const Left(Failure('No data received from Cart API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint('🛒 Exception in cartOperationApi: $e');
      return Left(Failure(
        'Exception occurred while performing cart operation: $e',
        500,
      ));
    }
  }

  @override
  Future<Either<Failure, CartResponseModel>> addServiceToCart({
    required int serviceId,
    int? questionOptionId,
    SpecialOptionConfig? specialOptionConfig,
    List<InputAddon>? addons,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.addService,
      service: ServiceItem(
        serviceId: serviceId,
        questionOptionId: questionOptionId,
        specialOptionConfig: specialOptionConfig,
      ),
      addons: addons,
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> addPackageToCart({
    required int packageId,
    List<InputAddon>? addons,
    int? selectedServiceOptionId,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.addPackage,
      packageId: packageId,
      selectedServiceOptionId: selectedServiceOptionId,
      addons: addons,
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> addPackageServiceToCart({
    required int packageBookingId,
    int? packageId,
    int? packageServiceId,
    int? selectedServiceOptionId,
    List<InputAddon>? addons,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.addPackageService,
      packageId: packageId,
      packageBookingId: packageBookingId,
      packageServiceId: packageServiceId,
      selectedServiceOptionId: selectedServiceOptionId,
      addons: addons,
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> removeServiceFromCart({
    required int serviceId,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.removeService,
      serviceId: serviceId,
    );
    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> removeAllServiceFromCart() async {
    final request = CartOperationRequest(
      action: CartAction.clear,
    );
    return cartOperationApi(request: request);
  }

@override
  Future<Either<Failure, CartResponseModel>> addAddonToCart({
    required InputAddon addon,
  }) async {
    debugPrint('🛒 Adding single addon: ${addon.toJson()}');
    final request = CartOperationRequest(
      action: CartAction.addAddon,
      addon: addon,
    );
    debugPrint('🛒 Request JSON: ${request.toJson()}');
    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> removeAddonFromCart({
    required int addonId,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.removeAddon,
      addonId: addonId,
    );
    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> updateAddonInCart({
    required InputAddon addon,
  }) async {
    debugPrint('🛒 Updating addon: ${addon.toJson()}');
    final request = CartOperationRequest(
      action: CartAction.updateAddon,
      addon: addon,
    );
    debugPrint('🛒 Request JSON: ${request.toJson()}');
    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> updateCartInfo({
    CartInfo? cartInfo,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.updateCartInfo,
      cartInfo: CartInfo(
        name: cartInfo?.name,
        phone: cartInfo?.phone,
        addressId: cartInfo?.addressId,
        scheduleSlot: cartInfo?.scheduleSlot,
        note: cartInfo?.note,
        categoryId: cartInfo?.categoryId,
        addMembership: cartInfo?.addMembership,
        couponCode: cartInfo?.couponCode,
      ),
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> getCart() async {
    final request = CartOperationRequest(
      action: CartAction.get,
    );
    return cartOperationApi(request: request);
  }

  Future<Either<Failure, CartResponseModel>> clearCart() async {
    final request = CartOperationRequest(
      action: CartAction.clear,
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> duplicatePackageBooking({
    required int packageBookingId,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.duplicatePackageBooking,
      packageBookingId: packageBookingId,
    );

    return cartOperationApi(request: request);
  }

  @override
  Future<Either<Failure, CartResponseModel>> duplicateServiceBooking({
    required int bookingId,
  }) async {
    final request = CartOperationRequest(
      action: CartAction.duplicateServiceBooking,
      bookingId: bookingId,
    );

    return cartOperationApi(request: request);
  }

}
