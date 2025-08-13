import 'dart:async';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    debugPrint('Wallet Payment Success: ${response.paymentId}');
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

/// Dialog for wallet payment processing - similar to PaymentProcessingDialog
class WalletPaymentProcessingDialog extends ConsumerStatefulWidget {
  final double amount;
  final VoidCallback onPaymentCompleted;
  final VoidCallback onRetryPayment;

  const WalletPaymentProcessingDialog({
    super.key,
    required this.amount,
    required this.onPaymentCompleted,
    required this.onRetryPayment,
  });

  @override
  ConsumerState<WalletPaymentProcessingDialog> createState() => _WalletPaymentProcessingDialogState();
}

class _WalletPaymentProcessingDialogState extends ConsumerState<WalletPaymentProcessingDialog>
    with TickerProviderStateMixin {
  
  Timer? _statusCheckTimer;
  Timer? _timeoutTimer;
  StreamSubscription<Map<String, dynamic>?>? _walletPaymentSubscription;

  PaymentState _paymentState = PaymentState.pending;
  String _statusText = "pending_payment";
  bool _isNavigating = false;
  Map<String, dynamic>? _walletPayment;

  late AnimationController _pulseController;
  late AnimationController _successController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _successScaleAnimation;
  late Animation<double> _successOpacityAnimation;

  // State configuration maps
  static const Map<PaymentState, String> _titles = {
    PaymentState.pending: "Payment Pending",
    PaymentState.processing: "Processing Payment",
    PaymentState.completed: "Payment Completed!",
    PaymentState.failed: "Payment Failed",
  };

  static const Map<PaymentState, String> _messages = {
    PaymentState.pending: "Please complete the payment process. Do not close this screen until payment is confirmed.",
    PaymentState.processing: "Your payment is being processed. Please wait while we verify your transaction.",
    PaymentState.completed: "Your wallet top-up was successful!",
    PaymentState.failed: "Payment could not be processed. Please try again or contact support if the issue persists.",
  };

  static const Map<PaymentState, Color> _colors = {
    PaymentState.pending: Colors.orange,
    PaymentState.processing: Colors.blue,
    PaymentState.completed: Colors.green,
    PaymentState.failed: Colors.red,
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _initializePaymentFlow();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _successController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _successScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );

    _successOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.easeIn),
    );

    _pulseController.repeat(reverse: true);
  }

  void _initializePaymentFlow() {
    debugPrint('WalletPaymentProcessingDialog initialized for amount: ${widget.amount}');

    // Start listening immediately
    _startListeningToStatus();

    // Check status immediately and then periodically
    _checkStatus();
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkStatus());
    _timeoutTimer = Timer(const Duration(minutes: 5), _handleTimeout);
  }

  void _startListeningToStatus() {
    if (!mounted) return;

    debugPrint('Starting to listen to wallet payment status');

    // Listen to wallet payment status
    _walletPaymentSubscription = ref
        .read(profileServiceProvider)
        .streamWalletPaymentStatus()
        .listen(
          (payment) {
        debugPrint('Wallet payment stream update received: ${payment?['status']}');
        _handleWalletPaymentUpdate(payment);
      },
      onError: (error) {
        debugPrint('Error in wallet payment stream: $error');
        if (mounted) _updatePaymentState(PaymentState.failed);
      },
    );
  }

  void _handleWalletPaymentUpdate(Map<String, dynamic>? payment) {
    if (payment == null || !mounted) return;

    setState(() => _walletPayment = payment);

    final status = payment['status'] as String?;
    debugPrint('Processing wallet payment update with status: $status');
    setState(() => _statusText = status ?? 'pending');

    if (status == 'created') {
      _updatePaymentState(PaymentState.pending);
    } else if (status == 'captured') {
      _updatePaymentState(PaymentState.completed);
    } else if (status == 'failed') {
      _updatePaymentState(PaymentState.failed);
    } else {
      _updatePaymentState(PaymentState.processing);
    }
  }

  Future<void> _checkStatus() async {
    if (!mounted) return;

    try {
      // For wallet payments, we rely on the stream
      // No manual check needed as polling is already implemented in streamWalletPaymentStatus
    } catch (e) {
      debugPrint('Error checking status: $e');
    }
  }

  void _updatePaymentState(PaymentState newState) {
    if (!mounted || _paymentState == newState) return;

    setState(() => _paymentState = newState);

    if (newState == PaymentState.completed) {
      _pulseController.stop();
      _successController.forward();
      Future.delayed(const Duration(seconds: 2), _handlePaymentCompletion);
    } else if (newState == PaymentState.failed) {
      _pulseController.stop();
    }
  }

  void _handlePaymentCompletion() {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;
    debugPrint('Handling wallet payment completion');

    // Call the completion callback
    if (widget.onPaymentCompleted != null) {
      widget.onPaymentCompleted();
    }

    // Close the dialog
    Navigator.of(context).pop();
  }

  void _handleTimeout() {
    if (mounted && _paymentState != PaymentState.completed) {
      _updatePaymentState(PaymentState.failed);
    }
  }

  @override
  void dispose() {
    _walletPaymentSubscription?.cancel();
    _statusCheckTimer?.cancel();
    _timeoutTimer?.cancel();
    _pulseController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentColor = _colors[_paymentState]!;

    return PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 340),
          decoration: BoxDecoration(
            color: Theme.of(context).dialogBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildAnimatedIcon(currentColor),
                const SizedBox(height: 24),
                _buildTitle(currentColor),
                const SizedBox(height: 16),
                _buildMessage(),
                if (_walletPayment != null && _paymentState == PaymentState.completed) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Amount: ₹${(_walletPayment!['amount'] as num?)?.toInt().toString() ?? '0'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                _buildActionButton(currentColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(Color color) {
    if (_paymentState == PaymentState.completed) {
      return AnimatedBuilder(
        animation: _successController,
        builder: (context, child) {
          return Transform.scale(
            scale: _successScaleAnimation.value,
            child: Opacity(
              opacity: _successOpacityAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),
          );
        },
      );
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getIconForState(_paymentState),
              color: Colors.white,
              size: 40,
            ),
          ),
        );
      },
    );
  }

  IconData _getIconForState(PaymentState state) {
    switch (state) {
      case PaymentState.pending:
        return Icons.pending;
      case PaymentState.processing:
        return Icons.sync;
      case PaymentState.completed:
        return Icons.check;
      case PaymentState.failed:
        return Icons.error;
    }
  }

  Widget _buildTitle(Color color) {
    return Text(
      _titles[_paymentState]!,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: color,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage() {
    return Text(
      _messages[_paymentState]!,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Colors.grey[600],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildActionButton(Color color) {
    if (_paymentState == PaymentState.completed) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _handlePaymentCompletion,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Close'),
        ),
      );
    }

    if (_paymentState == PaymentState.failed) {
      return Row(
        children: [
          Expanded(
            child: TextButton(
              onPressed: widget.onRetryPayment,
              child: const Text('Retry'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Text('Close'),
      ),
    );
  }
}

enum PaymentState { pending, processing, completed, failed } 