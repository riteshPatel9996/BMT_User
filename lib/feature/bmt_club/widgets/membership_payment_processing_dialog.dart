import 'dart:async';

import 'package:bookmytask/feature/bmt_club/repository/bmt_club_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Dialog for membership payment processing - EXACT same design as wallet payment dialog
class MembershipPaymentProcessingDialog extends ConsumerStatefulWidget {
  final int planId;
  final double amount;
  final Map<String, dynamic> plan;
  final VoidCallback onPaymentCompleted;
  final VoidCallback onRetryPayment;

  const MembershipPaymentProcessingDialog({
    Key? key,
    required this.planId,
    required this.amount,
    required this.plan,
    required this.onPaymentCompleted,
    required this.onRetryPayment,
  }) : super(key: key);

  @override
  ConsumerState<MembershipPaymentProcessingDialog> createState() =>
      _MembershipPaymentProcessingDialogState();
}

class _MembershipPaymentProcessingDialogState
    extends ConsumerState<MembershipPaymentProcessingDialog>
    with TickerProviderStateMixin {

  Timer? _statusCheckTimer;
  Timer? _timeoutTimer;
  StreamSubscription<Map<String, dynamic>?>? _membershipPaymentSubscription;

  PaymentState _paymentState = PaymentState.pending;
  String _statusText = "pending_payment";
  bool _isNavigating = false;
  Map<String, dynamic>? _membershipPayment;

  late AnimationController _pulseController;
  late AnimationController _successController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _successScaleAnimation;
  late Animation<double> _successOpacityAnimation;

  // State configuration maps - EXACT same as wallet dialog
  static const Map<PaymentState, String> _titles = {
    PaymentState.pending: "Payment Pending",
    PaymentState.processing: "Processing Payment",
    PaymentState.completed: "Payment Completed!",
    PaymentState.failed: "Payment Failed",
  };

  static const Map<PaymentState, String> _messages = {
    PaymentState.pending: "Please complete the payment process. Do not close this screen until payment is confirmed.",
    PaymentState.processing: "Your payment is being processed. Please wait while we verify your transaction.",
    PaymentState.completed: "Your membership subscription was successful!",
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
    debugPrint('MembershipPaymentProcessingDialog initialized for plan: ${widget.planId}, amount: ${widget.amount}');

    // Start listening immediately
    _startListeningToStatus();

    // Check status immediately and then periodically
    _checkStatus();
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkStatus());
    _timeoutTimer = Timer(const Duration(minutes: 5), _handleTimeout);
  }

  void _startListeningToStatus() {
    if (!mounted) return;

    debugPrint('Starting to listen to membership payment status');

    // Listen to membership payment status
    _membershipPaymentSubscription = ref
        .read(clubRepositoryProvider)
        .streamMembershipPaymentStatus()
        .listen(
          (payment) {
        debugPrint('Membership payment stream update received: ${payment?['status']}');
        _handleMembershipPaymentUpdate(payment);
      },
      onError: (error) {
        debugPrint('Error in membership payment stream: $error');
        if (mounted) _updatePaymentState(PaymentState.failed);
      },
    );
  }

  void _handleMembershipPaymentUpdate(Map<String, dynamic>? payment) {
    if (payment == null || !mounted) return;

    setState(() => _membershipPayment = payment);

    final status = payment['status'] as String?;
    debugPrint('Processing membership payment update with status: $status');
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
      // For membership payments, we rely on the stream
      // No manual check needed as polling is already implemented in streamMembershipPaymentStatus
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
    debugPrint('Handling membership payment completion');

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
    _membershipPaymentSubscription?.cancel();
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
                if (_membershipPayment != null && _paymentState == PaymentState.completed) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Plan: ${widget.plan['name'] ?? 'Club Membership'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Amount: ₹${widget.amount.toStringAsFixed(0)}',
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