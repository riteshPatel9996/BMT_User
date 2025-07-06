import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/fetch_addons_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_price_breakdown.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/add_task_web.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/payment_processing_widget.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:bookmytask/core/config/config.dart';
import '../providers/fetch_booking_confirmed.dart';
import '../screens/Booking_confirmed_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/web/web_booking_confirmation_screen.dart';
import '../models/addons_model.dart';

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
      'theme': {'color': '#3399cc'},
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
    // Validate packageId for package service booking
    if (isPackageServiceBooking && packageId == null) {
      _showToast('Package ID is required for package service booking');
      return;
    }
    // For normal package booking, use service.id as packageId
    if (service.type == "PACKAGE" && !isPackageServiceBooking) {
      packageId = service.id;
    }
    // Use service-specific loading state
    if (service.id == null) {
      // Handle case where service ID is null
      return;
    }
    ref.read(serviceLoadingProvider.notifier).setLoading(service.id!, true);

    try {
      // For question-based services without optionId, show questions first
      if ((service.pricingType == "QUESTION_BASED" ||
              (service.type == "PACKAGE" &&
                  service.packageSubtype == "LINKED_TO_SERVICE")) &&
          optionId == null &&
          !isPackageServiceBooking) {
        ref.read(bookingProvider.notifier).reset();

        try {
          int serviceIdToUse = service.id!;
          String serviceNameToUse = service.name ?? '-';
          // If it's a package, fetch the actual service ID from the package
          if (service.type == "PACKAGE" &&
              service.packageSubtype == "LINKED_TO_SERVICE") {
            serviceIdToUse = await ref
                .read(fetchServiceIdForPackageProvider(service.id!).future);
          }

          ref
              .read(serviceLoadingProvider.notifier)
              .setLoading(service.id!, false);

          // Show questions sheet - it will handle navigation
          if (kIsWeb) {
            showDialog(
              context: context,
              builder: (context) => CommonWebModalSheet(
                child: IntrinsicWidth(
                  child: IntrinsicHeight(
                    child: DynamicQuestionnaireWidget(
                      service: service,
                      categoryId: categoryId,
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
                  categoryId: categoryId,
                  serviceName: serviceNameToUse,
                  serviceId: serviceIdToUse,
                  packageId: packageId,
                  packageBookingId: packageBookingId,
                ),
              ),
            );
          }
        } catch (e) {
          ref
              .read(serviceLoadingProvider.notifier)
              .setLoading(service.id!, false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading package details: $e')),
          );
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
                    child: AddTaskWebModelSheet(
                      service: service,
                      isYourTaskList: false,
                      categoryId: categoryId,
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
              builder: (context) => AddTaskModelSheet(
                service: service,
                isYourTaskList: false,
                categoryId: categoryId,
                packageId: packageId,
                packageBookingId: packageBookingId,
                isPackageServiceBooking: isPackageServiceBooking,
                optionId: optionId,
              ),
            );
          }
        } else {
          // For services without addons
          await updatePriceBreakdown(
            serviceId: service.id.toString(),
            optionId: optionId,
            isFromPackage: service.type == "PACKAGE" && !isPackageServiceBooking,
            packageId: packageId,
            isPackageServiceBooking: isPackageServiceBooking,
          );

          if (isFromTaskDetails) {
            // If from task details, use pushReplacement to replace the task details screen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(
                  service: service,
                  optionId: optionId,
                  selectedAddons: [],
                  canEditAddons: hasAddons,
                  packageId: packageId,
                  isFromPackage: service.type == "PACKAGE" && !isPackageServiceBooking,
                  categoryId: categoryId,
                  packageBookingId: packageBookingId,
                  isPackageServiceBooking: isPackageServiceBooking,
                ),
              ),
            );
          } else {
            // If from services list, use push to keep the services list in history
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CartPage(
                  service: service,
                  optionId: optionId,
                  selectedAddons: [],
                  canEditAddons: hasAddons,
                  packageId: packageId,
                  isFromPackage: service.type == "PACKAGE" && !isPackageServiceBooking,
                  categoryId: categoryId,
                  packageBookingId: packageBookingId,
                  isPackageServiceBooking: isPackageServiceBooking,
                ),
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

  Future<int?> bookTask({
    required int categoryId,
    required int? serviceId,
    required int? optionId,
    required bool isFromPackage,
    required int? packageId,
    int? packageBookingId,
    required BuildContext context,
  }) async {
    final navigator = Navigator.of(context);

    final bookingData = ref.read(bookingProvider);
    final userDetails = ref.read(fetchCurrentUserProvider).value;
    final addresses = ref.read(addressProvider).value;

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
        : userDetails?.name;

    final phone = bookingData.phoneNumber?.isNotEmpty == true
        ? bookingData.phoneNumber
        : userDetails?.phoneNumber;

    final addressId = bookingData.address?.id ??
        (addresses != null && addresses.isNotEmpty ? addresses[0].id : null);

    final booking = BookingModel(
        categoryId: categoryId,
        serviceId: serviceId,
        addressId: addressId,
        scheduleSlot: bookingData.taskSchedule,
        note: bookingData.notes,
        name: name,
        phone: phone,
        pricingBreakdown: bookingData.priceBreakdown!,
        questionOptionId: optionId,
        addonIds: bookingData.addons.isNotEmpty
            ? bookingData.addons
                .map((addon) => addon.id!)
                .where((id) => id != null)
                .toList()
            : null,
        packageBookingId: packageBookingId,
        packageId: packageId);

    try {
      int? bookingId;
      String? razorpayOrderId;

      if (isFromPackage && packageId != null) {
        // For packages, call bookPackageApi
        final packageResult =
            await ref.read(taskRepositoryProvider).bookPackageApi(
                  packageId: packageId,
                  selectedServiceOptionId: optionId,
                  pricingBreakdown: bookingData.priceBreakdown!,
                );

        final packageData = packageResult.fold(
          (failure) {
            _showToast('Package booking failed: ${failure.message}');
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
        final bookingResult = await ref
            .read(taskRepositoryProvider)
            .addBookingApi(booking: booking);

        final result = bookingResult.fold(
          (failure) {
            _showToast('Booking failed: ${failure.message}');
            return null;
          },
          (data) {
            // Don't reset booking provider here - wait for payment success
            bookingId = data['booking_id'];
            razorpayOrderId = data['razorpay_order_id'];
            return data;
          },
        );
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
          ref.read(bookingProvider.notifier).reset();
          ref.invalidate(fetchAllServiceBookingProvider);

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
            );
          } else {
            navigator.pushReplacement(
              MaterialPageRoute(
                builder: (context) => BookingConfirmedScreen(
                  bookingId: bookingId,
                  isPackage: isFromPackage,
                ),
              ),
            );
          }
          return bookingId;
        }

        // Show payment processing dialog
        if (context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            useSafeArea: true,
            builder: (dialogContext) => PaymentProcessingDialog(
              bookingId: bookingId!,
              isPackage: isFromPackage,
              onPaymentCompleted: () {
                ref.read(bookingProvider.notifier).reset();
                ref.invalidate(fetchAllServiceBookingProvider);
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
                );
              },
            ),
          );
        }

        // Open Razorpay for payment if we have order ID
        if (razorpayOrderId != null) {
          Future.delayed(Duration(milliseconds: 700), () {
            debugPrint('Opening Razorpay payment gateway');
            _openRazorpayCheckout(orderId: razorpayOrderId!);
          });
        } else {
          _showToast('Payment information not available');
        }
        return bookingId;
      }
      return null;
    } catch (e) {
      _showToast('An error occurred: $e');
      return null;
    }
  }

  Future<void> updatePriceBreakdown({
    required String? serviceId,
    required int? optionId,
    required bool isFromPackage,
    required bool isPackageServiceBooking,
    required int? packageId,
  }) async {
    try {
      final bookingData = ref.read(bookingProvider);
      final addonIds = bookingData.addons.map((a) => a.id.toString()).toList();

      BreakDownPrice breakdown;
      if (isFromPackage && packageId != null) {
        breakdown = await ref.read(breakdownPriceProvider((
          packageId
              .toString(), // Use packageId as serviceId for normal package booking
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "PACKAGE",
          packageId.toString()
        )).future);
      } else if (isPackageServiceBooking == true) {
        print('Using PACKAGE_BOOKING type');
        if (packageId == null) {
          throw Exception('packageId is required for package service booking');
        }
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId ?? '',
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "PACKAGE_BOOKING",
          packageId.toString()
        )).future);
      } else {
        breakdown = await ref.read(breakdownPriceProvider((
          serviceId ?? '',
          addonIds.isEmpty ? [] : addonIds,
          optionId?.toString(),
          "SERVICE",
          null
        )).future);
      }

      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
      return;
    } catch (e) {
      _showToast('Error updating price breakdown: $e');
      print('Error updating price breakdown: $e');
      return;
    }
  }

  void _showToast(String message) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  void dispose() {
    _razorpay.clear();
  }

  // Use the consolidated function for addon payments
  void processAddonPayment({required String orderId}) {
    _openRazorpayCheckout(
      orderId: orderId,
      description: 'Add-on Payment',
      isAddon: true,
    );
  }
}
