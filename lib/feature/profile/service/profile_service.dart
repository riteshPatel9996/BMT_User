import 'dart:async';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/dialog_processing_payment_widget_wallet.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../provider/post_booking_addons_pricing.dart';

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

  /// Stream to check wallet payment status
  Stream<Map<String, dynamic>?> streamWalletPaymentStatus() {
    // Use a polling approach to check payment status every 2 seconds
    return Stream.periodic(const Duration(seconds: 2)).asyncMap((_) async {
      try {
        // Get the latest wallet top-up payment for the current user
        final userId = Supabase.instance.client.auth.currentUser?.id;
        if (userId == null) return null;

        final data = await Supabase.instance.client
            .from('payments')
            .select()
            .eq('user_id', userId)
            .eq('payment_for', 'wallet_topup')
            .order('created_at', ascending: false)
            .limit(1);
        
        if (data == null || (data is List && data.isEmpty)) {
          return null;
        }

        final paymentData = data.first;
        debugPrint('Wallet payment status: ${paymentData['status']} for user: $userId');
        return paymentData;
      } catch (e) {
        debugPrint('Error in streamWalletPaymentStatus: $e');
        return null;
      }
    });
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
            // Show payment processing dialog
            if (context.mounted) {
              showDialog(
                context: context,
                barrierDismissible: false,
                useSafeArea: true,
                builder: (dialogContext) => WalletPaymentProcessingDialog(
                  amount: amount,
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
          final message = data['data'] ?? data['message'] ?? 'Unknown response';
          final order = data['order'];
          
          if (success) {
            if (message == 'Payment created' && order != null) {
              // New payment created
              final razorpayOrderId = order['id'];
              final paymentMethod = data['payment_method'];
              
              if (paymentMethod == 'wallet') {
                // Wallet payment completed successfully
                _showToast('Payment completed successfully using wallet!');
                Navigator.of(context).pop(); // Go back to previous page
              } else if (razorpayOrderId != null) {
                // Razorpay payment required - open checkout
                Future.delayed(Duration(milliseconds: 700), () {
                  debugPrint('Opening Razorpay payment gateway for final payment');
                  _openRazorpayCheckout(
                    orderId: razorpayOrderId,
                    description: 'Complete Payment',
                  );
                });
              } else {
                _showToast('Payment information not available');
              }
            } else if (message == 'Payment already created' && order != null) {
              // Payment already exists, check if we need to open Razorpay
              final razorpayOrderId = order['razorpay_order_id'];
              final paymentType = order['type'];
              
              if (paymentType == 'wallet') {
                // Wallet payment completed successfully
                _showToast('Payment completed successfully using wallet!');
                Navigator.of(context).pop(); // Go back to previous page
              } else if (razorpayOrderId != null) {
                // Razorpay payment required - open checkout
                Future.delayed(Duration(milliseconds: 700), () {
                  debugPrint('Opening Razorpay payment gateway for existing order');
                  _openRazorpayCheckout(
                    orderId: razorpayOrderId,
                    description: 'Complete Payment',
                  );
                });
              } else {
                _showToast('Payment information not available');
              }
            } else {
              _showToast('Payment failed: $message');
            }
          } else {
            _showToast('Payment failed: $message');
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