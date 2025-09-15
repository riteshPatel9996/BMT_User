import 'dart:async';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/provider/post_booking_addons_pricing.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/payment/widgets/payment_processing_sheet.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';


final profileServiceProvider = Provider.autoDispose<ProfileService>((ref) {
  final service = ProfileService(ref: ref);

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

class ProfileService {
  final Ref ref;
  late Razorpay _razorpay;

  ProfileService({required this.ref}) {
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
      debugPrint('Forcing a status check after wallet payment success');
      // We don't need to do anything here - the dialog will check status automatically
    });
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Wallet Payment Error: ${response.error}');
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    _showToast('Wallet Payment Failed: ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }

  void _openRazorpayCheckout({
    required String orderId,
    String description = 'Wallet Top-up Payment',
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
      debugPrint('Opening Razorpay checkout for wallet top-up with options: $options');
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Razorpay for wallet top-up: $e');
      _showToast('Error opening payment gateway: $e');
    }
  }

  /// Add money to wallet
  Future<void> addMoneyToWallet({
    required double amount,
    required BuildContext context,
  }) async {
    try {
      // Call the API to create wallet top-up order
      final result = await ref.read(profileRepositoryProvider).addMoneyToWalletApi(
        amount: amount,
      );

      result.fold(
        (failure) {
          _showToast('Failed to create wallet top-up order: ${failure.message}');
        },
        (data) {
          final razorpayOrderId = data['razorpay_order_id'];
          
          if (razorpayOrderId != null) {
            // Show payment processing sheet
            if (context.mounted) {
              showModalBottomSheet(
                context: context,
                isDismissible: false,
                enableDrag: false,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (dialogContext) => PaymentProcessingSheet(
                  amount: amount,
                  paymentType: 'wallet',
                  onPaymentCompleted: () {
                    debugPrint('Wallet top-up payment completed successfully');
                    ref.invalidate(walletBalanceProvider);
                  },
                  onRetryPayment: () async {
                    // Retry the payment
                    await addMoneyToWallet(
                      amount: amount,
                      context: context,
                    );
                  },
                ),
              );
            }

            // Open Razorpay for payment
            Future.delayed(Duration(milliseconds: 700), () {
              debugPrint('Opening Razorpay payment gateway for wallet top-up');
              _openRazorpayCheckout(orderId: razorpayOrderId);
            });
          } else {
            _showToast('Payment information not available');
          }
        },
      );
    } catch (e) {
      _showToast('An error occurred: $e');
      debugPrint('Error in addMoneyToWallet: $e');
    }
  }

  /// Initiate final payment for complete payment
  Future<void> initiateFinalPayment({
    required int bookingId,
    required bool useWallet,
    required BuildContext context,
  }) async {
    try {
      final result = await ref.read(taskRepositoryProvider).finalPaymentApi(
        bookingId: bookingId,
        useWallet: useWallet,
      );

      result.fold(
        (failure) {
          _showToast('Failed to create payment order: ${failure.message}');
        },
        (data) {
          final success = data['success'] ?? false;
          final order = data['order'];
          
          if (!success || order == null) {
            _showToast('Payment failed: ${data['message'] ?? 'Unknown error'}');
            return;
          }

          // Check if wallet payment was successful (complete wallet payment)
          if (data['payment_method'] == 'wallet' || order['type'] == 'wallet') {
            _showToast('Payment completed successfully using wallet!');
            // Invalidate providers after successful wallet payment
            ref.invalidate(fetchPostBookingPriceProvider(bookingId));
            ref.invalidate(getServiceBookingDetailsProvider(bookingId));
            Navigator.of(context).pop();
            return;
          }

          // Get Razorpay order ID and open payment
          final razorpayOrderId = order['razorpay_order_id'] ?? order['id'];
          if (razorpayOrderId != null) {
            // Show payment processing sheet for Razorpay payments
            if (context.mounted) {
              showModalBottomSheet(
                context: context,
                isDismissible: false,
                enableDrag: false,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (dialogContext) => PaymentProcessingSheet(
                  amount: (order['amount'] ?? 0).toDouble(),
                  paymentType: 'complete_payment',
                  bookingId: bookingId,
                  onPaymentCompleted: () {
                    debugPrint('Complete payment completed successfully');
                    // Invalidate providers after successful payment
                    ref.invalidate(fetchPostBookingPriceProvider(bookingId));
                    ref.invalidate(getServiceBookingDetailsProvider(bookingId));
                  },
                  onRetryPayment: () async {
                    // Retry the payment
                    await initiateFinalPayment(
                      bookingId: bookingId,
                      useWallet: useWallet,
                      context: context,
                    );
                  },
                ),
              );
            }

            // Open Razorpay for payment
            Future.delayed(Duration(milliseconds: 700), () {
              debugPrint('Opening Razorpay payment gateway for complete payment');
              _openRazorpayCheckout(
                orderId: razorpayOrderId,
                description: 'Complete Payment',
              );
            });
          } else {
            _showToast('Payment information not available');
          }
        },
      );
    } catch (e) {
      _showToast('An error occurred: $e');
      debugPrint('Error in initiateFinalPayment: $e');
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
      fontSize: 16.0,
    );
  }

  void dispose() {
    _razorpay.clear();
  }
}