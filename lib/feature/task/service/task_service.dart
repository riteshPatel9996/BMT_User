import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/cart/addons/provider/addon_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/models/cart_item.dart';
import 'package:bookmytask/feature/task/models/multiservice_booking.dart';
import 'package:bookmytask/feature/task/providers/cart_provider.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:bookmytask/feature/cart/model/cart_model.dart';
import 'package:bookmytask/feature/task/providers/fetch_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/multi_service_price_breakdown_provider.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/payment/widgets/payment_processing_sheet.dart';
import 'package:bookmytask/feature/cart/widgets/category_conflict_dialog.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/service/screens/web_service_booking_page.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:bookmytask/core/config/config.dart';
import '../../cart/addons/addon_screen.dart';
import '../../cart/cart_screen.dart';
import '../providers/fetch_booking_confirmed.dart';
import '../screens/web/web_booking_confirmation_screen.dart';
import '../../../core/provider/guest_provider.dart';
import '../../../core/widgets/guest_signup_popup.dart';

final taskServiceProvider = Provider.autoDispose<TaskService>((ref) {
  final service = TaskService(ref: ref);

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

class TaskService {
  final Ref ref;
  late Razorpay _razorpay;

  TaskService({required this.ref}) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // Payment handlers
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('Payment Success: ${response.paymentId}');
    debugPrint('Order ID: ${response.orderId}');
    debugPrint('Signature: ${response.signature}');

    Future.delayed(const Duration(seconds: 10), () {
      debugPrint('Forcing a status check after payment success');
      // We don't need to do anything here - the dialog will check status automatically
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Payment Error:cancel :::: ${response.error}');
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    _showToast('Payment Failed: ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }

  void _openRazorpayCheckout({
    required String orderId,
    String description = 'Task Booking Payment',
    bool isAddon = false,
  }) {
    var options = {
      'key': Config.razorPayKeyId,
      'order_id': orderId,
      'name': 'BookMyTask',
      'description': description,
      'prefill': {
        'contact': '9876543210',
        'email': 'user@example.com',
      },
      'theme': {'color': '#61007D'},
      'method': {
        'netbanking': true,
        'card': true,
        'upi': true,
        'wallet': true,
      },
      'retry': false,
    };

    try {
      debugPrint(
          'Opening Razorpay checkout ${isAddon ? 'for addon payment ' : ''}with options: $options');
      _razorpay.open(options);
    } catch (e) {
      debugPrint(
          'Error opening Razorpay${isAddon ? ' for addon payment' : ''}: $e');
      _showToast('Error opening payment gateway: $e');
    }
  }

  // Check for category conflict and package-service conflict
  Future<bool> _handleCategoryConflict(BuildContext context, int categoryId,
      {bool isPackage = false}) async {
    final cartNotifier = ref.read(cartProvider.notifier);
    final currentCart = ref.read(cartProvider);

    // Check if cart is not empty
    if (currentCart.isNotEmpty) {
      // Check for package-service conflict first
      final hasPackagesInCart =
          currentCart.any((item) => cartNotifier.isPackageItem(item));
      final hasServicesInCart =
          currentCart.any((item) => !cartNotifier.isPackageItem(item));

      String? conflictType;
      if (isPackage && hasServicesInCart) {
        conflictType = 'service_package_conflict';
      } else if (!isPackage && hasPackagesInCart) {
        conflictType = 'package_service_conflict';
      }

      // Handle package-service conflict or category conflict
      if (conflictType != null ||
          cartNotifier.hasDifferentCategory(categoryId)) {
        final currentCategoryName = cartNotifier.getCartCategoryName();
        final newCategoryName = cartNotifier.getCategoryNameById(categoryId);

        final shouldReplace = await CategoryConflictDialog.show(
              context,
              currentCategoryName: currentCategoryName ?? 'Unknown Category',
              newCategoryName: newCategoryName ?? 'Unknown Category',
              conflictType: conflictType, // Pass the conflict type
            ) ??
            false;

        if (shouldReplace) {
          // User chose to replace, clear cart
          cartNotifier.clearCart();
          return true;
        } else {
          // User cancelled
          return false;
        }
      }
    }

    // No conflict
    return true;
  }

  Future<void> addTask(
    ServiceModel service,
    int categoryId,
    BuildContext context,
    WidgetRef widgetRef, {
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking = false,
    int? optionId,
    bool isFromTaskDetails = false,
  }) async {
    // Check if user is in guest mode and show signup popup
    final isGuest = ref.read(isGuestProvider);
    if (isGuest) {
      GuestSignupHelper.showSignupPopup(context);
      return;
    }

    if (isPackageServiceBooking && packageId == null) {
      _showToast('Package ID is required for package service booking');
      return;
    }
    if (service.type == "PACKAGE" && !isPackageServiceBooking) {
      packageId = service.id;
    }
    if (service.id == null) {
      return;
    }
    ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, true);

    try {
      if ((service.pricingType == "QUESTION_BASED" ||
              (service.type == "PACKAGE" &&
                  service.packageSubtype == "LINKED_TO_SERVICE")) &&
          optionId == null &&
          !isPackageServiceBooking) {
        ref.read(bookingProvider.notifier).reset();

        try {
          int serviceIdToUse = service.id!;
          String serviceNameToUse = service.name ?? '-';
          if (service.type == "PACKAGE" &&service.packageSubtype == "LINKED_TO_SERVICE") {
            serviceIdToUse = await ref.read(fetchServiceIdForPackageProvider(service.id!).future);
          }
          ref
              .read(serviceLoadingProvider.notifier)
              .setLoading(service.id!, false);
          if (kIsWeb) {
            showDialog(
              context: context,
              builder: (context) => CommonWebModalSheet(
                child: IntrinsicWidth(
                  child: IntrinsicHeight(
                    child: DynamicQuestionnaireWidget(
                      service: service,
                      serviceName: serviceNameToUse,
                      serviceId: serviceIdToUse,
                      packageId: packageId,
                      packageBookingId: packageBookingId,
                    ),
                  ),
                ),
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => CommonBottomSheet(
                child: DynamicQuestionnaireWidget(
                  service: service,
                  serviceName: serviceNameToUse,
                  serviceId: serviceIdToUse,
                  packageId: packageId,
                  packageBookingId: packageBookingId,
                ),
              ),
            );
          }
        } catch (e) {
          ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading package details: $e')),);
        }
      } else {
        // For non-question based services or services with optionId, check addons first
        final hasAddons = !(await shouldSkipAddOnsStep(service));

        if (hasAddons) {
          // Show AddTaskModelSheet - it will handle navigation to cart
          if (kIsWeb) {
            showDialog(
              context: context,
              builder: (context) => CommonWebModalSheet(
                child: IntrinsicWidth(
                  child: IntrinsicHeight(
                    child: AddonScreenModelSheet(
                      service: service,
                      isYourTaskList: false,
                      packageId: packageId,
                      packageBookingId: packageBookingId,
                      isPackageServiceBooking: isPackageServiceBooking,
                    ),
                  ),
                ),
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => AddonScreenModelSheet(
                service: service,
                isYourTaskList: false,
                packageId: packageId,
                packageBookingId: packageBookingId,
                isPackageServiceBooking: isPackageServiceBooking,
                optionId: optionId,
              ),
            );
          }
        } else {
          // Check for category conflict first
          final isServicePackage = service.type == "PACKAGE" ||
              packageId != null ||
              isPackageServiceBooking;
          final canProceed = await _handleCategoryConflict(context, categoryId,
              isPackage: isServicePackage);
          if (!canProceed) {
            ref
                .read(serviceLoadingProvider.notifier)
                .setLoading(service.id!, false);
            return; // User cancelled
          }

          if (isPackageServiceBooking) {
            // For package service booking, don't add to cart count but navigate to cart
            // The cart will handle the package service booking flow
            if (isFromTaskDetails) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreenPage(),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartScreenPage(),
                ),
              );
            }
          } else {
            // For regular services, add to cart
            final cartItem = CartItem(
              service: service,
              questionOptionId: optionId,
              addons: [], // No addons
              addonSelections: {}, // No addon selections
              packageId: packageId,
              packageBookingId: packageBookingId,
              isPackageServiceBooking: isPackageServiceBooking,
              categoryId: categoryId,
            );

            // Add to cart
            ref.read(cartProvider.notifier).addToCart(cartItem);
          }

          if (isFromTaskDetails) {
            // If from task details, use pushReplacement to replace the task details screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CartScreenPage(),
              ),
            );
          } else {
            // If from services list, use push to keep the services list in history
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartScreenPage(),
              ),
            );
          }
        }
      }
    } catch (e) {
      print('Error in addTask: $e');
    } finally {
      ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, false);
    }
  }

  Future<bool> shouldSkipAddOnsStep(ServiceModel? service) async {
    try {
      final addOns = await ref.read(addOnsProvider(service?.id ?? 0).future);
      if (addOns.isEmpty) {
        return true;
      }
      return false;
    } catch (e) {
      return true;
    }
  }

  /// Book task using cart data from fetchCartProvider
  Future<int?> bookTaskFromCart({
    required BuildContext context,
    bool payNow = true,
    bool useWallet = false,
  }) async {
    final navigator = Navigator.of(context);

    try {
      // Get cart data from fetchCartProvider
      final cartAsync = ref.read(fetchCartProvider);
      final cart = cartAsync.when(
        data: (data) => data.cart,
        loading: () => null,
        error: (error, stack) => null,
      );

      if (cart == null) {
        return null;
      }

      int? bookingId;
      String? razorpayOrderId;
      final isFromPackage = cart.packageData != null;

      if (cart.packageData != null) {
        // Handle package booking
        final packageId = cart.packageData!.id;
        final optionId = cart.serviceItems.isNotEmpty
            ? cart.serviceItems.first.questionOptionId
            : null;

        final packageResult =
            await ref.read(taskRepositoryProvider).bookPackageApi(
                  packageId: packageId,
                  selectedServiceOptionId: optionId,
                  pricingBreakdown: cart.pricingSummary!,
                  useWallet: useWallet,
                );

        final packageData = packageResult.fold(
          (failure) {
            if (failure.message != null &&
                failure.message!.contains('No availability at')) {
              _showSlotAvailabilityError(failure.message!);
            } else {
              _showToast('Package booking failed: ${failure.message}');
            }
            return null;
          },
          (data) => data,
        );

        if (packageData != null) {
          bookingId = packageData['booking_id'];
          razorpayOrderId = packageData['razorpay_order_id'];
        }
      } else {
        // Handle service booking
        final multipleServiceBooking =
            _createMultipleServiceBookingFromCart(cart, payNow, useWallet);

        final bookingResult =
            await ref.read(taskRepositoryProvider).addMultipleServiceBookingApi(
                  booking: multipleServiceBooking,
                );

        final result = bookingResult.fold(
          (failure) {
            _showToast('Service booking failed: ${failure.message}');
            return null;
          },
          (data) => data,
        );

        if (result != null) {
          bookingId = result['booking_id'];
          razorpayOrderId = result['razorpay_order_id'];
        }
      }

      if (bookingId != null) {
        // Check if this is a zero price booking
        bool isZeroPriceBooking = false;
        final toPay = cart.pricingSummary?.toPay;
        if (toPay == null) {
          isZeroPriceBooking = true;
        } else if (toPay is num) {
          isZeroPriceBooking = toPay <= 0;
        } else {
          final toPayStr = toPay.toString();
          final toPayNum = double.tryParse(toPayStr);
          isZeroPriceBooking = toPayNum != null && toPayNum <= 0;
        }

        if (isZeroPriceBooking) {
          // Zero price booking - navigate directly to confirmation
          if (!context.mounted) {
            debugPrint('Context no longer mounted, cannot navigate');
            return bookingId;
          }

          try {
            if (kIsWeb) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => WebBookingConfirmationScreen(
                    isComeFromBookingDetailConfirmation: false,
                    bookingId: bookingId,
                    isPackage: isFromPackage,
                  ),
                ),
              ).then((_) {
                _resetStateAfterBooking();
              }).catchError((error) {
                debugPrint('Navigation error: $error');
              });
            } else {
              navigator
                  .pushReplacement(
                MaterialPageRoute(
                  builder: (context) => BookingConfirmedScreen(
                    bookingId: bookingId,
                    isPackage: isFromPackage,
                  ),
                ),
              )
                  .then((_) {
                _resetStateAfterBooking();
              }).catchError((error) {
                debugPrint('Navigation error: $error');
              });
            }
          } catch (e) {
            debugPrint('Error during navigation: $e');
            _showToast('Navigation error occurred');
          }
          return bookingId;
        }

        // Handle payment flow based on payment method
        if (context.mounted) {
          if (!payNow) {
            // Pay Later: Direct navigation to booking confirmation
            debugPrint('Pay Later booking detected, navigating to confirmation');
            
            try {
              if (kIsWeb) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WebBookingConfirmationScreen(
                      isComeFromBookingDetailConfirmation: false,
                      bookingId: bookingId!,
                      isPackage: isFromPackage,
                    ),
                  ),
                ).then((_) {
                  _resetStateAfterBooking(useWallet: useWallet);
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              } else {
                navigator.pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => BookingConfirmedScreen(
                      bookingId: bookingId!,
                      isPackage: isFromPackage,
                    ),
                  ),
                ).then((_) {
                  _resetStateAfterBooking(useWallet: useWallet);
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              }
            } catch (e) {
              debugPrint('Error during navigation: $e');
              _showToast('Navigation error occurred');
            }
            return bookingId;
          } else if (payNow) {
          // Check if this is a complete wallet payment (no Razorpay order needed)
          if (razorpayOrderId == null && useWallet) {
            // Complete wallet payment - navigate directly to confirmation
            debugPrint(
                'Complete wallet payment detected, navigating to confirmation');

            try {
              if (kIsWeb) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WebBookingConfirmationScreen(
                      isComeFromBookingDetailConfirmation: false,
                      bookingId: bookingId,
                      isPackage: isFromPackage,
                    ),
                  ),
                ).then((_) {
                  _resetStateAfterBooking(useWallet: useWallet);
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              } else {
                navigator
                    .pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => BookingConfirmedScreen(
                      bookingId: bookingId,
                      isPackage: isFromPackage,
                    ),
                  ),
                )
                    .then((_) {
                  _resetStateAfterBooking(useWallet: useWallet);
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              }
            } catch (e) {
              debugPrint('Error during navigation: $e');
              _showToast('Navigation error occurred');
            }
          } else {
            // Partial wallet payment or non-wallet payment - show processing dialog
            showModalBottomSheet(
              context: context,
              isDismissible: false,
              enableDrag: false,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (dialogContext) => PaymentProcessingSheet(
                bookingId: bookingId,
                isPackage: isFromPackage,
                paymentType: 'booking',
                onPaymentCompleted: () {
                  _resetStateAfterBooking(useWallet: useWallet);
                },
                onRetryPayment: () async {
                  await bookTaskFromCart(
                    context: context,
                    payNow: payNow,
                    useWallet: useWallet,
                  );
                },
              ),
            );

            // Open Razorpay for payment only if we have a Razorpay order ID
            if (razorpayOrderId != null) {
              Future.delayed(Duration(milliseconds: 700), () {
                debugPrint('Opening Razorpay payment gateway');
                _openRazorpayCheckout(orderId: razorpayOrderId!);
              });
            }
          }
          }
        }
        return bookingId;
      }

      return null;
    } catch (e) {
      _showToast('An error occurred: $e');
      return null;
    }
  }

  /// Reset state after successful booking
  void _resetStateAfterBooking({bool useWallet = false}) {
    try {
      ref.read(bookingProvider.notifier).reset();
      ref.invalidate(fetchAllServiceBookingProvider);
      ref.invalidate(userServiceBookingsProvider);
      ref.invalidate(getUserPackageBookingsApiProvider);
      // Clear the cart after successful booking
      ref.read(cartProvider.notifier).clearCart();
      ref.invalidate(cartProvider);
      ref.invalidate(fetchCartProvider);
      // Invalidate wallet balance if wallet was used
      if (useWallet) {
        ref.invalidate(walletBalanceProvider);
      }
    } catch (e) {
      debugPrint('Error resetting state after booking: $e');
    }
  }

  /// Create MultipleServiceBookingModel from cart data
  MultipleServiceBookingModel _createMultipleServiceBookingFromCart(
      Cart cart, bool payNow, bool useWallet) {
    // Collect all addons from cart addonsDetails
    final allAddons = <Map<String, dynamic>>[];
    if (cart.addonsDetails != null) {
      for (final addonDetail in cart.addonsDetails!) {
        final addonData = <String, dynamic>{
          'id': addonDetail.id,
          'service_id': addonDetail.serviceId,
        };

        // Add addon-specific data based on type
        if (addonDetail.count != null && addonDetail.count! > 0) {
          addonData['count'] = addonDetail.count;
        }
        if (addonDetail.selectedTypeId != null) {
          addonData['selected_type_id'] = addonDetail.selectedTypeId;
        }
        if (addonDetail.selectedQuestionOptionId != null) {
          addonData['selected_question_option_id'] =
              addonDetail.selectedQuestionOptionId;
        }

        allAddons.add(addonData);
      }
    }

    // Create service items from cart service items
    final serviceItems = cart.serviceItems
        .map((item) => ServiceItem(
              serviceId: item.serviceId,
              questionOptionId: item.questionOptionId,
            ))
        .toList();

    return MultipleServiceBookingModel(
      serviceItems: serviceItems,
      note: cart.note,
      name: cart.name,
      phone: cart.phone,
      // addressId: cart.addressId ?? 0,
      addressId: 0,
      scheduleSlot:
          cart.scheduleSlot != null ? DateTime.parse(cart.scheduleSlot!) : null,
      pricingBreakdown: cart.pricingSummary!,
      questionOptionId: null,
      addons: allAddons,
      packageBookingId: null,
      packageId: null,
      payNow: payNow,
      useWallet: useWallet,
      couponCode: cart.couponCode,
      addMembership: cart.addMembership, // Include addMembership from cart
    );
  }

  Future<int?> bookTask({
    required int categoryId,
    required int? serviceId,
    required int? optionId,
    required bool isFromPackage,
    required int? packageId,
    int? packageBookingId,
    required BuildContext context,
    bool payNow = true, // Add payNow parameter with default true
    bool useWallet = false, // Add useWallet parameter with default false
  }) async {
    final navigator = Navigator.of(context);

    final bookingData = ref.read(bookingProvider);
    // Get user details using proper async pattern
    final userAsync = ref.read(fetchCurrentUserProvider);
    final userDetails = await userAsync.when(
      data: (user) => user,
      loading: () => throw Exception('User not loaded'),
      error: (error, stack) => throw Exception('User loading error: $error'),
    );
    
    // Get addresses using proper async pattern
    final addressesAsync = ref.read(addressProvider);
    final addresses = await addressesAsync.when(
      data: (addresses) => addresses,
      loading: () => throw Exception('Addresses not loaded'),
      error: (error, stack) => throw Exception('Addresses loading error: $error'),
    );

    if (!isFromPackage && bookingData.taskSchedule == null) {
      _showToast('Please select a date and time to schedule the task');
      return null;
    }
    if (bookingData.priceBreakdown == null) {
      _showToast('Price breakdown not available. Please try again.');
      return null;
    }

    final name = bookingData.name?.isNotEmpty == true
        ? bookingData.name
        : userDetails.name;

    final phone = bookingData.phoneNumber?.isNotEmpty == true
        ? bookingData.phoneNumber
        : userDetails.phoneNumber;

    final addressId = bookingData.address?.id ??
        (addresses.isNotEmpty ? addresses[0].id : null);

    try {
      int? bookingId;
      String? razorpayOrderId;

      if (isFromPackage && packageId != null) {
        // For packages, call bookPackageApi with new format
        final packageResult =
            await ref.read(taskRepositoryProvider).bookPackageApi(
                  packageId: packageId,
                  selectedServiceOptionId: optionId,
                  pricingBreakdown: bookingData.priceBreakdown!,
                  useWallet: useWallet, // Pass useWallet parameter
                );

        final packageData = packageResult.fold(
          (failure) {
            // Check if this is a slot availability error
            if (failure.message != null &&
                failure.message!.contains('No availability at')) {
              // Show a more user-friendly error message for slot availability
              _showSlotAvailabilityError(failure.message!);
            } else {
              _showToast('Package booking failed: ${failure.message}');
            }
            return null;
          },
          (data) {
            // Don't reset booking provider here - wait for payment success
            return data;
          },
        );

        if (packageData != null) {
          bookingId = packageData['booking_id'];
          razorpayOrderId = packageData['razorpay_order_id'];
        }
      } else {
        // For regular services, call addBookingApi
        // Get cart items for multi-service support
        final cartItems = ref.read(cartProvider);
        final cartItemsForCategory =
            cartItems.where((item) => item.categoryId == categoryId).toList();

        if (cartItemsForCategory.isNotEmpty) {
          // Check if this is a package booking
          final isPackageBooking = cartItemsForCategory.any(
              (item) => item.isPackageServiceBooking || item.packageId != null);

          if (isPackageBooking) {
            // Handle package booking from cart
            final packageItem = cartItemsForCategory.firstWhere(
              (item) => item.isPackageServiceBooking || item.packageId != null,
              orElse: () => cartItemsForCategory.first,
            );

            final cartPackageId =
                packageItem.packageId ?? packageItem.service.id;
            final cartOptionId = packageItem.questionOptionId;

            // Call bookPackageApi for package from cart
            final packageResult =
                await ref.read(taskRepositoryProvider).bookPackageApi(
                      packageId: cartPackageId ?? 0, // Fix null safety issue
                      selectedServiceOptionId: cartOptionId,
                      pricingBreakdown: bookingData.priceBreakdown!,
                      useWallet: useWallet,
                    );

            final packageData = packageResult.fold(
              (failure) {
                if (failure.message != null &&
                    failure.message!.contains('No availability at')) {
                  _showSlotAvailabilityError(failure.message!);
                } else {
                  _showToast('Package booking failed: ${failure.message}');
                }
                return null;
              },
              (data) {
                return data;
              },
            );

            if (packageData != null) {
              bookingId = packageData['booking_id'];
              razorpayOrderId = packageData['razorpay_order_id'];
            }
          } else {
            // Multi-service booking - use addMultipleServiceBookingApi
            final multipleServiceBooking = _createMultipleServiceBooking(
              cartItems: cartItemsForCategory,
              bookingData: bookingData,
              name: name,
              phone: phone,
              addressId: 0, //0 for now testing //addressId
              packageBookingId: packageBookingId,
              payNow: payNow, // Pass the payNow parameter
              useWallet: useWallet, // Pass the useWallet parameter
            );

            // Call the addMultipleServiceBookingApi
            final bookingResult = await ref
                .read(taskRepositoryProvider)
                .addMultipleServiceBookingApi(booking: multipleServiceBooking);

            final result = bookingResult.fold(
              (failure) {
                // Debug logging to see what error we're getting
                debugPrint('Booking error received: ${failure.message}');
                debugPrint('Error code: ${failure.errorCode}');

                // Check if this is a slot availability error
                if (failure.message != null &&
                    failure.message!.contains('No availability at')) {
                  debugPrint('Slot availability error detected!');
                  // Show a more user-friendly error message for slot availability
                  _showSlotAvailabilityError(failure.message!);
                } else {
                  debugPrint('Regular booking error, showing generic message');
                  _showToast('Booking failed: ${failure.message}');
                }
                return null;
              },
              (data) {
                // Don't reset booking provider here - wait for payment success
                bookingId = data['booking_id'];
                razorpayOrderId = data['razorpay_order_id'];
                return data;
              },
            );

            if (result != null && !payNow) {
              // Pay Later: Direct navigation to booking confirmation
              // Don't reset state before navigation - do it after successful navigation

              // Check if context is still valid
              if (!context.mounted) {
                debugPrint('Context no longer mounted, cannot navigate');
                return bookingId;
              }

              try {
                if (kIsWeb) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WebBookingConfirmationScreen(
                        isComeFromBookingDetailConfirmation: false,
                        bookingId: bookingId!,
                        isPackage: isFromPackage, // Set to true for packages
                      ),
                    ),
                  ).then((_) {
                    // Reset state after successful navigation
                    try {
                      ref.read(bookingProvider.notifier).reset();
                      ref.invalidate(fetchAllServiceBookingProvider);
                      // Clear the cart after successful booking
                      ref.read(cartProvider.notifier).clearCart();
                      // Invalidate wallet balance if wallet was used
                      if (useWallet) {
                        ref.invalidate(walletBalanceProvider);
                      }
                    } catch (e) {
                      debugPrint('Error resetting state after navigation: $e');
                    }
                  }).catchError((error) {
                    debugPrint('Navigation error: $error');
                  });
                } else {
                  navigator
                      .pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => BookingConfirmedScreen(
                        bookingId: bookingId!,
                        isPackage: isFromPackage, // Set to true for packages
                      ),
                    ),
                  )
                      .then((_) {
                    // Reset state after successful navigation
                    try {
                      ref.read(bookingProvider.notifier).reset();
                      ref.invalidate(fetchAllServiceBookingProvider);
                      // Clear the cart after successful booking
                      ref.read(cartProvider.notifier).clearCart();
                      // Invalidate wallet balance if wallet was used
                      if (useWallet) {
                        ref.invalidate(walletBalanceProvider);
                      }
                    } catch (e) {
                      debugPrint('Error resetting state after navigation: $e');
                    }
                  }).catchError((error) {
                    debugPrint('Navigation error: $error');
                  });
                }
              } catch (e) {
                debugPrint('Error during navigation: $e');
                _showToast('Navigation error occurred');
              }
              return bookingId;
            }
          }
        } else {
          // Single service booking - use existing addBookingApi
          // final bookingResult = await ref
          //     .read(taskRepositoryProvider)
          //     .addBookingApi(booking: booking);

          // final result = bookingResult.fold(
          //   (failure) {
          //       _showToast('Booking failed: ${failure.message}');
          //       return null;
          //   },
          //   (data) {
          //       // Don't reset booking provider here - wait for payment success
          //       bookingId = data['booking_id'];
          //       razorpayOrderId = data['razorpay_order_id'];
          //       return data;
          //   },
          // );
        }
      }

      if (bookingId != null) {
        bool isZeroPriceBooking = false;
        final toPay = bookingData.priceBreakdown?.toPay;
        if (toPay == null) {
          isZeroPriceBooking = true;
        } else if (toPay is num) {
          isZeroPriceBooking = toPay <= 0;
        } else {
          final toPayStr = toPay.toString();
          final toPayNum = double.tryParse(toPayStr);
          isZeroPriceBooking = toPayNum != null && toPayNum <= 0;
        }
        if (isZeroPriceBooking) {
          // Don't reset state before navigation - do it after successful navigation

          // Check if context is still valid
          if (!context.mounted) {
            debugPrint('Context no longer mounted, cannot navigate');
            return bookingId;
          }

          try {
            if (kIsWeb) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => WebBookingConfirmationScreen(
                    isComeFromBookingDetailConfirmation: false,
                    bookingId: bookingId,
                    isPackage: isFromPackage,
                  ),
                ),
              ).then((_) {
                // Reset state after successful navigation
                try {
                  ref.read(bookingProvider.notifier).reset();
                  ref.invalidate(fetchAllServiceBookingProvider);
                  // Clear the cart after successful booking
                  ref.read(cartProvider.notifier).clearCart();
                } catch (e) {
                  debugPrint('Error resetting state after navigation: $e');
                }
              }).catchError((error) {
                debugPrint('Navigation error: $error');
              });
            } else {
              navigator
                  .pushReplacement(
                MaterialPageRoute(
                  builder: (context) => BookingConfirmedScreen(
                    bookingId: bookingId,
                    isPackage: isFromPackage,
                  ),
                ),
              )
                  .then((_) {
                // Reset state after successful navigation
                try {
                  ref.read(bookingProvider.notifier).reset();
                  ref.invalidate(fetchAllServiceBookingProvider);
                  // Clear the cart after successful booking
                  ref.read(cartProvider.notifier).clearCart();
                } catch (e) {
                  debugPrint('Error resetting state after navigation: $e');
                }
              }).catchError((error) {
                debugPrint('Navigation error: $error');
              });
            }
          } catch (e) {
            debugPrint('Error during navigation: $e');
            _showToast('Navigation error occurred');
          }
          return bookingId;
        }

        // Handle payment flow based on payment method
        if (context.mounted && payNow) {
          // Check if this is a complete wallet payment (no Razorpay order needed)
          if (razorpayOrderId == null && useWallet) {
            // Complete wallet payment - navigate directly to confirmation
            debugPrint(
                'Complete wallet payment detected, navigating to confirmation');

            try {
              if (kIsWeb) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WebBookingConfirmationScreen(
                      isComeFromBookingDetailConfirmation: false,
                      bookingId: bookingId!,
                      isPackage: isFromPackage,
                    ),
                  ),
                ).then((_) {
                  // Reset state after successful navigation
                  try {
                    ref.read(bookingProvider.notifier).reset();
                    ref.invalidate(fetchAllServiceBookingProvider);
                    ref.invalidate(userServiceBookingsProvider);
                    ref.invalidate(getUserPackageBookingsApiProvider);
                    // Clear the cart after successful payment completion
                    ref.read(cartProvider.notifier).clearCart();
                    // Invalidate wallet balance
                    ref.invalidate(walletBalanceProvider);
                  } catch (e) {
                    debugPrint('Error resetting state after navigation: $e');
                  }
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              } else {
                navigator
                    .pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => BookingConfirmedScreen(
                      bookingId: bookingId!,
                      isPackage: isFromPackage,
                    ),
                  ),
                )
                    .then((_) {
                  // Reset state after successful navigation
                  try {
                    ref.read(bookingProvider.notifier).reset();
                    ref.invalidate(fetchAllServiceBookingProvider);
                    ref.invalidate(userServiceBookingsProvider);
                    ref.invalidate(getUserPackageBookingsApiProvider);
                    // Clear the cart after successful payment completion
                    ref.read(cartProvider.notifier).clearCart();
                    // Invalidate wallet balance
                    ref.invalidate(walletBalanceProvider);
                  } catch (e) {
                    debugPrint('Error resetting state after navigation: $e');
                  }
                }).catchError((error) {
                  debugPrint('Navigation error: $error');
                });
              }
            } catch (e) {
              debugPrint('Error during navigation: $e');
              _showToast('Navigation error occurred');
            }
          } else {
            // Partial wallet payment or non-wallet payment - show processing dialog
            showModalBottomSheet(
              context: context,
              isDismissible: false,
              enableDrag: false,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (dialogContext) => PaymentProcessingSheet(
                bookingId: bookingId!,
                isPackage: isFromPackage,
                paymentType: 'booking',
                onPaymentCompleted: () {
                  ref.read(bookingProvider.notifier).reset();
                  ref.invalidate(fetchAllServiceBookingProvider);
                  ref.invalidate(userServiceBookingsProvider);
                  ref.invalidate(getUserPackageBookingsApiProvider);
                  // Clear the cart after successful payment completion
                  ref.read(cartProvider.notifier).clearCart();
                  // Invalidate wallet balance if wallet was used
                  if (useWallet) {
                    ref.invalidate(walletBalanceProvider);
                  }
                },
                onRetryPayment: () async {
                  await bookTask(
                    categoryId: categoryId,
                    serviceId: serviceId,
                    optionId: optionId,
                    isFromPackage: isFromPackage,
                    packageId: packageId,
                    packageBookingId: packageBookingId,
                    context: context,
                    payNow: payNow, // Pass the payNow parameter
                    useWallet: useWallet, // Pass the useWallet parameter
                  );
                },
              ),
            );

            // Open Razorpay for payment only if we have a Razorpay order ID
            if (razorpayOrderId != null) {
              Future.delayed(Duration(milliseconds: 700), () {
                debugPrint('Opening Razorpay payment gateway');
                _openRazorpayCheckout(orderId: razorpayOrderId!);
              });
            }
          }
        }
        return bookingId;
      }
      return null;
    } catch (e) {
      _showToast('An error occurred: $e');
      return null;
    }
  }

  // Future<void> updatePriceBreakdown({
  //   required String? serviceId,
  //   required int? optionId,
  //   required bool isFromPackage,
  //   required bool isPackageServiceBooking,
  //   required int? packageId,
  //   List<Map<String, dynamic>>? transformedAddons,
  // }) async {
  //   try {
  //     final bookingData = ref.read(bookingProvider);
  //
  //     // Use transformed addons if provided, otherwise fall back to old format
  //     List<Map<String, dynamic>> addons;
  //     if (transformedAddons != null) {
  //       addons = transformedAddons;
  //     } else {
  //       // Fallback: convert existing addons to simple format
  //       addons = bookingData.addons
  //           .where((a) => a.id != null) // Filter out addons without IDs
  //           .map((a) => {"id": a.id})
  //           .toList();
  //     }
  //
  //     print('Using addons for price breakdown: $addons');
  //
  //     BreakDownPrice breakdown;
  //     if (isFromPackage && packageId != null) {
  //       breakdown = await ref.read(breakdownPriceProvider((
  //         packageId
  //             .toString(), // Use packageId as serviceId for normal package booking
  //         addons.isEmpty ? [] : addons,
  //         optionId?.toString(),
  //         "PACKAGE",
  //         packageId.toString()
  //       )).future);
  //     } else if (isPackageServiceBooking == true) {
  //       print('Using PACKAGE_BOOKING type');
  //       if (packageId == null) {
  //         throw Exception('packageId is required for package service booking');
  //       }
  //       breakdown = await ref.read(breakdownPriceProvider((
  //         serviceId ?? '',
  //         addons.isEmpty ? [] : addons,
  //         optionId?.toString(),
  //         "PACKAGE_BOOKING",
  //         packageId.toString()
  //       )).future);
  //     } else {
  //       breakdown = await ref.read(breakdownPriceProvider((
  //         serviceId ?? '',
  //         addons.isEmpty ? [] : addons,
  //         optionId?.toString(),
  //         "SERVICE",
  //         null
  //       )).future);
  //     }
  //
  //     ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
  //     return;
  //   } catch (e) {
  //     _showToast('Error updating price breakdown: $e');
  //     print('Error updating price breakdown: $e');
  //     return;
  //   }
  // }

  // New method for updating price breakdown with packages
  Future<void> updatePackagePriceBreakdown({
    required int packageId,
    int? optionId,
    List<Map<String, dynamic>>? addons,
  }) async {
    try {
      // For packages, we need to send the data in package format
      final requestPayload = {
        "service_id": packageId, // Use packageId as service_id for packages
        "option_id": optionId,
        "package_id": packageId,
        "addons": addons ?? [],
        "type": "PACKAGE"
      };

      print('Package pricing request payload: $requestPayload');

      // Call the breakdown price provider with PACKAGE type
      final breakdown = await ref.read(breakdownPriceProvider((
        packageId.toString(),
        addons ?? [],
        optionId?.toString(),
        "PACKAGE",
        packageId.toString()
      )).future);

      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
      return;
    } catch (e) {
      _showToast('Error updating package price breakdown: $e');
      print('Error updating package price breakdown: $e');
      return;
    }
  }

  // New method for updating price breakdown with multiple services
  Future<void> updateMultiServicePriceBreakdown({
    required int categoryId,
    String? couponCode,
  }) async {
    try {
      final cartItems = ref.read(cartProvider);
      final cartItemsForCategory =
          cartItems.where((item) => item.categoryId == categoryId).toList();

      if (cartItemsForCategory.isEmpty) {
        print('No cart items found for category: $categoryId');
        return;
      }

      // Check if this is a package booking
      final isPackageBooking = cartItemsForCategory.any(
          (item) => item.isPackageServiceBooking || item.packageId != null);

      if (isPackageBooking) {
        // Handle package pricing
        final packageItem = cartItemsForCategory.firstWhere(
          (item) => item.isPackageServiceBooking || item.packageId != null,
          orElse: () => cartItemsForCategory.first,
        );

        final packageId = packageItem.packageId ??
            packageItem.service.id ??
            0; // Fix null safety issue
        final optionId = packageItem.questionOptionId;

        // Transform addons for package
        final packageAddons = <Map<String, dynamic>>[];
        for (final item in cartItemsForCategory) {
          for (final addon in item.addons) {
            final addonData = <String, dynamic>{
              'id': addon.id,
            };

            // Handle different addon types for packages
            final addonType = addon.addonType;
            if (addonType != null) {
              switch (addonType) {
                case AddonType.typeBased:
                  if (addon.pricingDetails != null &&
                      addon.pricingDetails!.isNotEmpty) {
                    final selectedDetail = addon.pricingDetails!.first;
                    if (selectedDetail.optionId != null) {
                      addonData['selected_type_id'] = selectedDetail.optionId;
                    }
                  }
                  break;
                case AddonType.countBased:
                  final selection = item.addonSelections[addon.id];
                  if (selection != null && selection['count'] != null) {
                    addonData['count'] = selection['count'];
                  }
                  break;
                case AddonType.multipleServices:
                  if (addon.pricingDetails != null) {
                    final selectedServices = addon.pricingDetails!
                        .where((detail) => detail.serviceId != null)
                        .map((detail) => {'service_id': detail.serviceId})
                        .toList();
                    if (selectedServices.isNotEmpty) {
                      addonData['selected_services_under_addon'] =
                          selectedServices;
                    }
                  }
                  break;
                default:
                  break;
              }
            }

            packageAddons.add(addonData);
          }
        }

        // Call package pricing breakdown
        await updatePackagePriceBreakdown(
          packageId: packageId,
          optionId: optionId,
          addons: packageAddons,
        );
        return;
      }

      // Transform cart items to API format for regular services
      final apiData = ref.read(cartProvider.notifier).toApiFormat();

      // Add coupon code to API data if provided
      if (couponCode != null && couponCode.isNotEmpty) {
        apiData['coupon_code'] = couponCode;
      }

      print('API data for price breakdown: $apiData');

      // Call the new API endpoint for multi-service price breakdown
      final breakdown =
          await ref.read(multiServiceBreakdownPriceProvider(apiData).future);

      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
      return;
    } catch (e) {
      _showToast('Error updating multi-service price breakdown: $e');
      print('Error updating multi-service price breakdown: $e');
      return;
    }
  }

  // Method to navigate to cart screen
  void navigateToCart(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CartScreenPage(),
      ),
    );
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength:
            Toast.LENGTH_LONG, // Changed from LENGTH_SHORT to LENGTH_LONG
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 3, // Changed from 1 to 3 seconds
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  /// Handles slot availability errors from the API
  void _showSlotAvailabilityError(String message) {
    // Show the actual error message from the API instead of overriding it
    String userMessage = message;
    String availableSlots = '';

    if (message.contains('Available slots:')) {
      try {
        final availableSlotsStart = message.indexOf('Available slots:');
        if (availableSlotsStart != -1) {
          availableSlots = message.substring(availableSlotsStart + 16).trim();
          // Keep the original message but add available slots info if present
          if (availableSlots.isNotEmpty &&
              availableSlots != 'none for the day') {
            userMessage = '$message';
          }
        }
      } catch (e) {
        debugPrint('Error parsing available slots: $e');
      }
    }

    _showToast(userMessage);

    if (availableSlots.isNotEmpty && availableSlots != 'none for the day') {
      _showSlotAvailabilityDialog(availableSlots);
    }
  }

  void _showSlotAvailabilityDialog(String availableSlots) {
    debugPrint('Available slots for user: $availableSlots');
  }

  void dispose() {
    _razorpay.clear();
  }

  void processAddonPayment({required String orderId}) {
    _openRazorpayCheckout(
      orderId: orderId,
      description: 'Add-on Payment',
      isAddon: true,
    );
  }

  MultipleServiceBookingModel _createMultipleServiceBooking({
    required List<CartItem> cartItems,
    required BookingData bookingData,
    required String? name,
    required String? phone,
    required int? addressId,
    int? packageBookingId,
    required bool payNow,
    required bool useWallet, // Add useWallet parameter
  }) {
    // Transform cart items to API format
    final apiData = ref.read(cartProvider.notifier).toApiFormat();

    // Get coupon code from cart items (assuming all items in same category have same coupon)
    final couponCode = cartItems.isNotEmpty ? cartItems.first.couponCode : null;

    // Collect all addons from all cart items, properly associated with their services
    final allAddons = <Map<String, dynamic>>[];
    for (final item in cartItems) {
      for (final addon in item.addons) {
        final addonData = <String, dynamic>{
          'id': addon.id,
          'service_id':
              item.service.id, // Associate addon with the service it belongs to
        };

        // Handle different addon types
        final addonType = addon.addonType;
        if (addonType != null) {
          switch (addonType) {
            case AddonType.typeBased:
              // For type-based addons, we need to find the selected option
              if (addon.pricingDetails != null &&
                  addon.pricingDetails!.isNotEmpty) {
                final selectedDetail = addon.pricingDetails!.first;
                if (selectedDetail.optionId != null) {
                  addonData['selected_type_id'] = selectedDetail.optionId;
                }
              }
              break;
            case AddonType.countBased:
              // For count-based addons, get the count from addon selections
              final selection = item.addonSelections[addon.id];
              if (selection != null && selection['count'] != null) {
                addonData['count'] = selection['count'];
              }
              break;
            case AddonType.multipleServices:
              // For multiple services addons
              if (addon.pricingDetails != null) {
                final selectedServices = addon.pricingDetails!
                    .where((detail) => detail.serviceId != null)
                    .map((detail) => {'service_id': detail.serviceId})
                    .toList();
                if (selectedServices.isNotEmpty) {
                  addonData['selected_services_under_addon'] = selectedServices;
                }
              }
              break;
            default:
              break;
          }
        }

        allAddons.add(addonData);
      }
    }

    // Create the MultipleServiceBookingModel
    return MultipleServiceBookingModel(
      serviceItems: cartItems
          .map((item) => ServiceItem(
                serviceId: item.service.id!,
                questionOptionId: item
                    .questionOptionId, // Pass the actual questionOptionId, which can be null
              ))
          .toList(),
      note: bookingData.notes,
      name: name,
      phone: phone,
      addressId: addressId,
      scheduleSlot: bookingData.taskSchedule,
      pricingBreakdown: bookingData.priceBreakdown!,
      questionOptionId:
          null, // This is for the overall booking, not individual services
      addons: allAddons,
      packageBookingId: null, // Set to null for regular service bookings
      packageId: null, // Set to null for regular service bookings
      payNow: payNow, // Include payNow in the model
      useWallet: useWallet, // Include useWallet in the model
      couponCode: couponCode, // Include coupon code in the model
    );
  }
}
