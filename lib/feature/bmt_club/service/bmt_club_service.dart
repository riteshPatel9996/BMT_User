import 'dart:async';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/feature/bmt_club/provider/loading_provider.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:bookmytask/feature/bmt_club/repository/bmt_club_repository.dart';
import 'package:bookmytask/feature/payment/widgets/payment_processing_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/foundation.dart';

final bmtClubServiceProvider = Provider.autoDispose<BmtClubService>((ref) {
  final service = BmtClubService(ref: ref);

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

class BmtClubService {
  final Ref ref;
  late Razorpay _razorpay;

  BmtClubService({required this.ref}) {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // Payment handlers
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    debugPrint('Membership Payment Success: ${response.paymentId}');
    debugPrint('Order ID: ${response.orderId}');
    debugPrint('Signature: ${response.signature}');
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    debugPrint('Membership Payment Error: ${response.error}');
    debugPrint('Payment Error: ${response.code} - ${response.message}');
    _showToast('Membership Payment Failed: ${response.message}');
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    debugPrint('External Wallet: ${response.walletName}');
  }

  void _openRazorpayCheckout({
    required String orderId,
    String description = 'Membership Subscription Payment',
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

    debugPrint('Opening Razorpay checkout for membership with options: $options');
    _razorpay.open(options);
  }

  /// Purchase membership
  Future<void> purchaseMembership({
    required int planId,
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    try {
      // Set loading state
      membershipLoadingNotifier.value = true;
      
      // Call the API to create membership order
      final result = await ref.read(clubRepositoryProvider).purchaseMembership(
        planId: planId,
      );

      result.fold(
        (failure) {
          // Reset loading state
          membershipLoadingNotifier.value = false;
          
          // Show error message
          _showToast('Failed to create membership order: ${failure.message}');
        },
        (data) {
          // Reset loading state
          membershipLoadingNotifier.value = false;
          
          final order = data['order'];
          final plan = data['plan'];
          
          if (order == null) {
            _showToast('Order information not available');
            return;
          }

          final razorpayOrderId = order['id'];
          final amount = order['amount'];
          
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
                  planId: planId,
                  amount: amount / 100, // Convert from paise to rupees
                  plan: plan,
                  paymentType: 'membership',
                  onPaymentCompleted: () {
                    // Invalidate user details to refresh membership status
                    ref.invalidate(userDetailsProvider);
                    
                    // Close the sheet
                    Navigator.of(dialogContext).pop();
                    
                    // Show success message
                    _showToast('🎉 Welcome to BMT Club!');
                  },
                  onRetryPayment: () async {
                    // Retry the payment
                    await purchaseMembership(
                      planId: planId,
                      context: context,
                      ref: ref,
                    );
                  },
                ),
              );
            }

            // Open Razorpay for payment
            Future.delayed(Duration(milliseconds: 700), () {
              _openRazorpayCheckout(orderId: razorpayOrderId);
            });
          } else {
            _showToast('Payment information not available');
          }
        },
      );
    } catch (e) {
      // Reset loading state
      membershipLoadingNotifier.value = false;
      
      _showToast('An error occurred: $e');
      debugPrint('Error in purchaseMembership: $e');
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
      fontSize: kIsWeb ? 16 : 16.sp,
    );
  }

  void dispose() {
    _razorpay.clear();
  }
} 