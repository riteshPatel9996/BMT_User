import 'dart:async';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/task/screens/web/web_booking_confirmation_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum PaymentState { pending, processing, completed, failed }

class PaymentProcessingDialog extends ConsumerStatefulWidget {
  final int bookingId;
  final bool isPackage;

  const PaymentProcessingDialog({
    super.key,
    required this.bookingId,
    required this.isPackage,
  });

  @override
  ConsumerState<PaymentProcessingDialog> createState() =>
      _PaymentProcessingDialogState();
}

class _PaymentProcessingDialogState
    extends ConsumerState<PaymentProcessingDialog>
    with TickerProviderStateMixin {
  StreamSubscription? _bookingStatusSubscription;
  Timer? _statusCheckTimer;
  Timer? _timeoutTimer;

  PaymentState _paymentState = PaymentState.pending;
  String _statusText = "pending_payment";
  bool _isNavigating = false;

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
    PaymentState.pending:
        "Please complete the payment process. Do not close this screen until payment is confirmed.",
    PaymentState.processing:
        "Your payment is being processed. Please wait while we verify your transaction.",
    PaymentState.completed:
        "Your payment was successful and your booking has been confirmed. Redirecting you to the confirmation page.",
    PaymentState.failed:
        "Payment could not be processed. Please try again or contact support if the issue persists.",
  };

  static const Map<PaymentState, Color> _colors = {
    PaymentState.pending: AppColors.primary,
    PaymentState.processing: Colors.orange,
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
    _pulseController =
        AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _successController = AnimationController(
        duration: const Duration(milliseconds: 800), vsync: this);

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
    debugPrint(
        'PaymentProcessingDialog initialized for booking ID: ${widget.bookingId}, isPackage: ${widget.isPackage}');

    // Start listening immediately - don't delay this
    _startListeningToStatus();

    // Check status immediately and then periodically
    _checkStatus();
    _statusCheckTimer =
        Timer.periodic(const Duration(seconds: 10), (_) => _checkStatus());
    _timeoutTimer = Timer(const Duration(minutes: 10), _handleTimeout);
  }

  void _startListeningToStatus() {
    if (!mounted) return;

    debugPrint(
        'Starting to listen to status for ID: ${widget.bookingId}, isPackage: ${widget.isPackage}');

    if (widget.isPackage) {
      // For package bookings, listen to package status
      _bookingStatusSubscription = ref
          .read(taskRepositoryProvider)
          .streamPackageStatus(widget.bookingId)
          .listen(
        (packageBooking) {
          debugPrint(
              'Package stream update received: ${packageBooking?.status}');
          _handlePackageUpdate(packageBooking);
        },
        onError: (error) {
          debugPrint('Error in package status stream: $error');
          if (mounted) _updatePaymentState(PaymentState.failed);
        },
      );
    } else {
      // For regular service bookings, listen to booking status
      _bookingStatusSubscription = ref
          .read(taskRepositoryProvider)
          .streamBookingStatus(widget.bookingId)
          .listen(
        (booking) {
          debugPrint('Booking stream update received: ${booking?.status}');
          _handleBookingUpdate(booking);
        },
        onError: (error) {
          debugPrint('Error in booking status stream: $error');
          if (mounted) _updatePaymentState(PaymentState.failed);
        },
      );
    }
  }

  void _handlePackageUpdate(UserPackage? packageBooking) {
    if (packageBooking == null || !mounted) return;

    final status = packageBooking.status ?? "pending_payment";
    debugPrint('Processing package update with status: $status');
    setState(() => _statusText = status);

    final stateMap = {
      'payment_completed': PaymentState.completed,
      'payment_processing': PaymentState.processing,
      'payment_failed': PaymentState.failed,
    };

    final newState = stateMap[status] ?? PaymentState.pending;
    _updatePaymentState(newState);
  }

  Future<void> _checkStatus() async {
    if (!mounted) return;

    try {
      if (widget.isPackage) {
        debugPrint(
            'Manually checking package status for ID: ${widget.bookingId}');
        final result = await ref
            .read(taskRepositoryProvider)
            .fetchPackageBookingById(widget.bookingId);
        result.fold(
          (failure) =>
              debugPrint('Failed to fetch package status: ${failure.message}'),
          (packageBooking) {
            debugPrint('Manual package check result: ${packageBooking.status}');
            _handlePackageUpdate(packageBooking);
          },
        );
      } else {
        debugPrint(
            'Manually checking booking status for ID: ${widget.bookingId}');
        final result = await ref
            .read(taskRepositoryProvider)
            .fetchBookingById(widget.bookingId);
        result.fold(
          (failure) =>
              debugPrint('Failed to fetch booking status: ${failure.message}'),
          (booking) {
            debugPrint('Manual booking check result: ${booking.status}');
            _handleBookingUpdate(booking);
          },
        );
      }
    } catch (e) {
      debugPrint('Error checking status: $e');
    }
  }

  void _handleBookingUpdate(BookingModel? booking) {
    if (booking == null || !mounted) return;

    final status = booking.status ?? "pending_payment";
    debugPrint('Processing booking update with status: $status');
    setState(() => _statusText = status);

    final stateMap = {
      'payment_completed': PaymentState.completed,
      'payment_processing': PaymentState.processing,
      'payment_failed': PaymentState.failed,
    };

    final newState = stateMap[status] ?? PaymentState.pending;
    _updatePaymentState(newState);
  }

  void _updatePaymentState(PaymentState newState) {
    if (!mounted || _paymentState == newState) return;

    debugPrint('Updating payment state from ${_paymentState} to ${newState}');
    setState(() => _paymentState = newState);

    if (newState == PaymentState.completed) {
      _pulseController.stop();
      _successController.forward();

      // Show the success state for at least 4 seconds
      debugPrint('Payment completed, showing success state for 4 seconds');

      // Cancel any existing timers to prevent multiple navigations
      _statusCheckTimer?.cancel();
      _timeoutTimer?.cancel();

      // Set a new timer to navigate after 4 seconds
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) {
          debugPrint('4 seconds passed, now navigating to confirmation screen');
          _navigateToConfirmation();
        }
      });
    }
  }

  void _navigateToConfirmation() {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;
    debugPrint('Navigating to booking confirmation screen');

    if (kIsWeb) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WebBookingConfirmationScreen(
            isComeFromBookingDetailConfirmation: true,
            bookingId: widget.bookingId,
            isPackage: widget.isPackage,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => BookingConfirmedScreen(
            bookingId: widget.bookingId,
            isPackage: widget.isPackage,
          ),
        ),
      );
    }
  }

  void _handleTimeout() {
    if (mounted && _paymentState != PaymentState.completed) {
      _updatePaymentState(PaymentState.failed);
    }
  }

  @override
  void dispose() {
    _bookingStatusSubscription?.cancel();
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
                const SizedBox(height: 24),
                _buildProgressIndicator(currentColor),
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
        builder: (context, child) => Transform.scale(
          scale: _successScaleAnimation.value,
          child: Opacity(
            opacity: _successOpacityAnimation.value,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check_circle_rounded, color: color, size: 50),
            ),
          ),
        ),
      );
    }

    if (_paymentState == PaymentState.failed) {
      return Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.error_outline_rounded, color: color, size: 50),
      );
    }

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) => Transform.scale(
        scale: _pulseAnimation.value,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(Color color) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _titles[_paymentState]!,
        key: ValueKey(_paymentState),
        style: appTextTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: color,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildMessage() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _messages[_paymentState]!,
        key: ValueKey(_paymentState),
        style: appTextTheme.bodyMedium?.copyWith(
          color: Colors.grey[600],
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildProgressIndicator(Color color) {
    if (_paymentState == PaymentState.completed ||
        _paymentState == PaymentState.failed) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: _paymentState == PaymentState.processing
                      ? color
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Step ${_paymentState == PaymentState.processing ? '2' : '1'} of 3',
          style: appTextTheme.bodySmall?.copyWith(color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildActionButton(Color color) {
    // Only show button for failed state, otherwise return empty
    if (_paymentState == PaymentState.failed) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Close'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
