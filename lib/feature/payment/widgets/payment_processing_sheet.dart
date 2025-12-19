import 'dart:async';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/loader.dart';
import 'package:bookmytask/feature/payment/repository/payment_repository.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/screens/Booking_confirmed_screen.dart';
import 'package:bookmytask/feature/task/screens/web/web_booking_confirmation_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../provider/payment_enum.dart';

enum PaymentState { pending, processing, completed, failed, retrying }

class PaymentProcessingSheet extends ConsumerStatefulWidget {
  final int? bookingId;
  final bool? isPackage;
  final double? amount;
  final int? planId;
  final Map<String, dynamic>? plan;
  final String? paymentType;
  final Function()? onPaymentCompleted;
  final Function()? onRetryPayment;
  final PaymentState? initialState;

  const PaymentProcessingSheet({
    super.key,
    this.bookingId,
    this.isPackage,
    this.amount,
    this.planId,
    this.plan,
    this.paymentType = 'booking',
    this.onPaymentCompleted,
    this.onRetryPayment,
    this.initialState,
  });

  @override
  ConsumerState<PaymentProcessingSheet> createState() => _PaymentProcessingSheetState();
}

class _PaymentProcessingSheetState extends ConsumerState<PaymentProcessingSheet>
    with TickerProviderStateMixin {
  StreamSubscription? _bookingStatusSubscription;
  StreamSubscription? _walletPaymentSubscription;
  Timer? _statusCheckTimer;
  Timer? _timeoutTimer;

  PaymentState _paymentState = PaymentState.pending;
  bool _isNavigating = false;
  Map<String, dynamic>? _paymentData;

  late AnimationController _pulseController;
  late AnimationController _successController;

  @override
  void initState() {
    super.initState();
    // Set initial state if provided
    if (widget.initialState != null) {
      _paymentState = widget.initialState!;
    }
    _initializeAnimations();
    _initializePaymentFlow();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    _successController = AnimationController(duration: const Duration(milliseconds: 800), vsync: this);

    _pulseController.repeat(reverse: true);
  }

  void _initializePaymentFlow() {
    debugPrint('PaymentProcessingSheet initialized for ${widget.paymentType}, bookingId: ${widget.bookingId}, isPackage: ${widget.isPackage}');
    
    // If starting in failed state, skip status listening
    if (_paymentState == PaymentState.failed) {
      debugPrint('PaymentProcessingSheet starting in failed state, skipping status listening');
      _pulseController.stop();
      return;
    }
    
    // Start listening immediately
    _startListeningToStatus();
    
    // Check status immediately and then periodically
    _checkStatus();
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkStatus());
    _timeoutTimer = Timer(const Duration(minutes: 5), _handleTimeout);
  }

  void _startListeningToStatus() {
    if (!mounted) return;

    debugPrint('Starting to listen to status for ID: ${widget.bookingId}');

    if (widget.isPackage == true && widget.bookingId != null) {
      // For package bookings, listen to package status
      _bookingStatusSubscription = ref
          .read(paymentRepositoryProvider)
          .streamPackageStatus(widget.bookingId!)
          .listen(
            (packageBooking) {
          debugPrint('Package stream update received: ${packageBooking?.status}');
          _handlePackageUpdate(packageBooking);
        },
        onError: (error) {
          debugPrint('Error in package status stream: $error');
          if (mounted) _updatePaymentState(PaymentState.failed);
        },
      );
    } else if (widget.paymentType == 'wallet') {
      _walletPaymentSubscription = ref
          .read(paymentRepositoryProvider)
          .streamPaymentStatus(PaymentType.walletTopup)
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
    } else if (widget.paymentType == 'booking' && widget.bookingId != null) {
      // For regular service bookings, listen to booking status
      _bookingStatusSubscription = ref
          .read(paymentRepositoryProvider)
          .streamBookingStatus(widget.bookingId!)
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
    } else if (widget.paymentType == 'membership') {
      _walletPaymentSubscription = ref
          .read(paymentRepositoryProvider)
          .streamPaymentStatus(PaymentType.membership)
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
    } else if (widget.paymentType == 'complete_payment') {
      _walletPaymentSubscription = ref
          .read(paymentRepositoryProvider)
          .streamPaymentStatus(PaymentType.completePayment)
          .listen(
            (payment) {
          debugPrint('Complete payment stream update received: ${payment?['status']}');
          _handleCompletePaymentUpdate(payment);
        },
        onError: (error) {
          debugPrint('Error in complete payment stream: $error');
          if (mounted) _updatePaymentState(PaymentState.failed);
        },
      );
    }
  }


  void _handlePackageUpdate(UserPackage? packageBooking) {
    if (packageBooking == null || !mounted) return;

    final status = packageBooking.status ?? "pending_payment";
    debugPrint('Processing package update with status: $status');

    final stateMap = {
      'payment_completed': PaymentState.completed,
      'payment_processing': PaymentState.processing,
      'payment_failed': PaymentState.failed,
    };

    final newState = stateMap[status] ?? PaymentState.pending;
    _updatePaymentState(newState);
  }

  void _handleBookingUpdate(BookingModel? booking) {
    if (booking == null || !mounted) return;

    final status = booking.status ?? "pending_payment";
    debugPrint('Processing booking update with status: $status');

    final stateMap = {
      'payment_completed': PaymentState.completed,
      'payment_processing': PaymentState.processing,
      'payment_failed': PaymentState.failed,
    };

    final newState = stateMap[status] ?? PaymentState.pending;
    _updatePaymentState(newState);
  }

  void _handleWalletPaymentUpdate(Map<String, dynamic>? payment) {
    if (payment == null || !mounted) return;

    setState(() => _paymentData = payment);

    final status = payment['status'] as String?;
    debugPrint('Processing wallet payment update with status: $status');

    if (status == 'created') {
      _updatePaymentState(PaymentState.pending);
    } else if (status == 'captured') {
      _updatePaymentState(PaymentState.completed);
    } else if (status == 'failed') {
      _updatePaymentState(PaymentState.failed); // Payment failed
    } else if (status == 'cancelled') {
      _updatePaymentState(PaymentState.failed); // Payment cancelled = failed
    } else {
      _updatePaymentState(PaymentState.processing);
    }
  }

  void _handleMembershipPaymentUpdate(Map<String, dynamic>? payment) {
    if (payment == null || !mounted) return;

    setState(() => _paymentData = payment);

    final status = payment['status'] as String?;
    debugPrint('Processing membership payment update with status: $status');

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

  void _handleCompletePaymentUpdate(Map<String, dynamic>? payment) {
    if (payment == null || !mounted) return;

    setState(() => _paymentData = payment);

    final status = payment['status'] as String?;
    debugPrint('Processing complete payment update with status: $status');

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
      if (widget.isPackage == true && widget.bookingId != null) {
        debugPrint('Manually checking package status for ID: ${widget.bookingId}');
        final result = await ref.read(taskRepositoryProvider).fetchPackageBookingById(widget.bookingId!);
        result.fold(
          (failure) => debugPrint('Failed to fetch package status: ${failure.message}'),
          (packageBooking) {
            debugPrint('Manual package check result: ${packageBooking.status}');
            _handlePackageUpdate(packageBooking);
          },
        );
      } else if (widget.paymentType == 'booking' && widget.bookingId != null) {
        debugPrint('Manually checking booking status for ID: ${widget.bookingId}');
        final result = await ref.read(taskRepositoryProvider).fetchBookingById(widget.bookingId!);
        result.fold(
          (failure) => debugPrint('Failed to fetch booking status: ${failure.message}'),
          (booking) {
            debugPrint('Manual booking check result: ${booking.status}');
            _handleBookingUpdate(booking);
          },
        );
      } else if (widget.paymentType == 'wallet' || widget.paymentType == 'membership') {
        // For wallet and membership payments, we rely on the stream
        // No manual check needed as polling is already implemented
      }
    } catch (e) {
      debugPrint('Error checking status: $e');
    }
  }

  void _updatePaymentState(PaymentState newState) {
    if (!mounted || _paymentState == newState) return;

    debugPrint('Updating payment state from ${_paymentState} to ${newState}');
    setState(() => _paymentState = newState);

    if (newState == PaymentState.completed) {
      _pulseController.stop();
      _successController.forward();

      // Show the success state for at least 5 seconds as requested
      debugPrint('Payment completed, showing success state for 5 seconds');

      // Cancel any existing timers to prevent multiple navigations
      _statusCheckTimer?.cancel();
      _timeoutTimer?.cancel();

      // Set a new timer to navigate after 5 seconds
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          debugPrint('5 seconds passed, now handling completion');
          _handlePaymentCompletion();
        }
      });
    } else if (newState == PaymentState.failed) {
      _pulseController.stop();
    }
  }

  void _handlePaymentCompletion() {
    if (!mounted || _isNavigating) return;

    _isNavigating = true;
    debugPrint('Handling payment completion');

    // Call the completion callback for all payment types
    if (widget.onPaymentCompleted != null) {
      widget.onPaymentCompleted!();
    }


    // For wallet, membership, and complete_payment, just close the sheet
    if (widget.paymentType == 'wallet' || widget.paymentType == 'membership' || widget.paymentType == 'complete_payment') {
      Navigator.of(context).pop();
      return;
    }

    // For regular bookings and packages, navigate to confirmation screen
    if (kIsWeb) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => WebBookingConfirmationScreen(
            isComeFromBookingDetailConfirmation: true,
            bookingId: widget.bookingId!,
            isPackage: widget.isPackage ?? false,
          ),
        ),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => BookingConfirmedScreen(
            bookingId: widget.bookingId!,
            isPackage: widget.isPackage ?? false,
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
    _walletPaymentSubscription?.cancel();
    _statusCheckTimer?.cancel();
    _timeoutTimer?.cancel();
    _pulseController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isMobileView = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    Widget content;
    
    switch (_paymentState) {
      case PaymentState.pending:
      case PaymentState.processing:
        content = ProcessingPaymentContent(
          paymentState: _paymentState,
          paymentType: widget.paymentType!,
        );
        break;
      case PaymentState.completed:
        content = PaymentCompletedContent(
          paymentType: widget.paymentType!,
          paymentData: _paymentData,
        );
        break;
      case PaymentState.retrying:
        content = RetryingPaymentContent(
          paymentType: widget.paymentType!,
        );
        break;
      case PaymentState.failed:
        content = PaymentFailedContent(
          paymentType: widget.paymentType!,
          onRetry: () {
            _updatePaymentState(PaymentState.retrying);
            if (widget.onRetryPayment != null) {
              widget.onRetryPayment!();
            }
          },
        );
        break;
    }

    if (isDesktopView || !isMobileView) {
      return CommonWebModalSheet(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.4,
          height: MediaQuery.of(context).size.height * 0.4,
          child: content,
        ),
      );
    }

    return CommonBottomSheet(
      child: content,
    );
  }
}

class ProcessingPaymentContent extends StatelessWidget {
  final PaymentState paymentState;
  final String paymentType;

  const ProcessingPaymentContent({
    super.key,
    required this.paymentState,
    required this.paymentType,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'Processing your payment...';
    String message = 'Please do not close this screen until payment is confirmed.';

    if (paymentState == PaymentState.pending) {
      title = 'Payment Pending';
      message = 'Please complete the payment process. Do not close this screen until payment is confirmed.';
    } else if (paymentState == PaymentState.processing) {
      title = 'Processing Payment';
      message = 'Your payment is being processed. Please wait while we verify your transaction.';
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Loading Animation
          const SizedBox(
              height: 120,
              width: 120,
              child: CommonLoader()),
          // Main Message
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Text(
            message,
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class PaymentFailedContent extends StatelessWidget {
  final String paymentType;
  final Function()? onRetry;

  const PaymentFailedContent({
    super.key,
    required this.paymentType,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'Oops, your payment failed';
    String message = "Looks like your payment didn't go through. If any amount got deducted, it'll bounce back to your original payment source within 48 hours.";

    if (paymentType == 'wallet') {
      title = 'Wallet Top-up Failed';
      message = "Your wallet top-up couldn't be completed. If any amount got deducted, it'll be refunded to your original payment source within 48 hours.";
    } else if (paymentType == 'membership') {
      title = 'Membership Payment Failed';
      message = "Your membership payment couldn't be completed. If any amount got deducted, it'll be refunded to your original payment source within 48 hours.";
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Cancel Icon at top
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              kIsWeb ? const SizedBox.shrink() : InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.cancel,
                  color: AppColors.secondary,
                  size: 30,
                ),
              ),
            ],
          ),
          // Loading Animation
          const SizedBox(
              height: 120,
              width: 120,
              child: CommonSadGifLoader()),
          // Main Message
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Text(
              message,
              style: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          verticalSpaceMedium,
          if (onRetry != null)
          InkWell(
              onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.primary
              ),
              child: Center(
                  child: Text("Retry payment", style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.white
                  )),
                ),
              ),
            )
          else
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                width: double.infinity,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: AppColors.primary
                ),
                child: Center(
                  child: Text("Close", style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.white
                  )),
              ),
            ),
          )
        ],
      ),
    );
  }
}
class PaymentCompletedContent extends StatelessWidget {
  final String paymentType;
  final Map<String, dynamic>? paymentData;

  const PaymentCompletedContent({
    super.key,
    required this.paymentType,
    this.paymentData,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'Payment completed!';
    String message = 'Thank you. Taking you to the confirmation page.';

    if (paymentType == 'wallet') {
      title = 'Wallet Top-up Successful!';
      message = 'Your wallet has been topped up successfully.';
    } else if (paymentType == 'membership') {
      title = 'Welcome to BMT Club!';
      message = 'Your membership has been activated successfully.';
    }

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Loading Animation
          const SizedBox(
              height: 120,
              width: 120,
              child: CommonSuccessTickGifLoader()),
          // Main Message
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Text(
            message,
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class RetryingPaymentContent extends StatelessWidget {
  final String paymentType;

  const RetryingPaymentContent({
    super.key,
    required this.paymentType,
  });

  @override
  Widget build(BuildContext context) {
    String title = 'Initiating payment...';
    String message = 'Please wait while we create a new payment order.';

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Loading Animation
          const SizedBox(
              height: 120,
              width: 120,
              child: CommonLoader()),
          // Main Message
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceRegular,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Text(
              message,
              style: appTextTheme.headlineSmall?.copyWith(
                color: AppColors.secondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}


