import 'package:bookmytask/feature/profile/widgets/cancelation_widgets_sheet/cancelation_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/common_bar_model_sheet.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/symmetric_padding.dart';
import '../../../task/providers/fetch_booking_confirmed.dart';
import '../../../task/repositories/task_repository.dart';
import '../../provider/get_user_service_bookings_provider.dart';
import 'cancellation_success_modal.dart';
import '../contact_details_widget.dart';
import 'cancellation_web_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CancellationBottomSheet {
  final BuildContext context;
  final VoidCallback? onReschedule;
  final int? bookingId;

  CancellationBottomSheet({
    required this.context,
    this.onReschedule,
    this.bookingId,
  });

  void show() {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    if (kIsWeb && isDesktopView) {
      // Show web dialog for desktop web platform
      showDialog(
        context: context,
        builder: (context) => CancellationWebDialog(
          bookingId: bookingId,
          onReschedule: onReschedule,
        ),
      );
    } else {
      // Show bottom sheet for mobile/tablet
      CommonBarModelSheet.show(
        child:  SymmetricPadding(
          vertical: 24,
          horizontal: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Why?🥺',
                    style: appTextTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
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
              verticalSpaceMedium,
              Text(
                'You can reschedule this booking as well.',
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceRegular,
              Text(
                "However, if you prefer to cancel, you can.\nNo worries, there won't be any charge.'",
                style: appTextTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              Text(
                'Our cancellation policy:',
                style: appTextTheme.titleSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              Text(
                "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
                style: appTextTheme.headlineSmall?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceRegular,
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  showDialog(
                    context: context,
                    barrierColor: Colors.black54,
                    builder: (context) => const CancellationPolicySheet(),
                  );
                },
                child: Text(
                  'Learn more',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF6A6A6A),
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (bookingId != null) {
                          CancelConfirmBottomSheet(
                            context: context,
                            bookingId: bookingId!,
                          ).show();
                        }
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Cancel booking',
                        style: appTextTheme.displaySmall?.copyWith(
                            color: Color(0xffD70015), fontSize: kIsWeb ? 16 : 16.sp),
                      ),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (onReschedule != null) {
                          onReschedule!();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Reschedule',
                        style: appTextTheme.displaySmall
                            ?.copyWith(color: Colors.white, fontSize: kIsWeb ? 16 : 16.sp),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        context: context
      );
      // showModalBottomSheet(
      //   context: context,
      //   shape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      //   ),
      //   builder: (context) {
      //     return Stack(
      //       clipBehavior: Clip.none,
      //       children: [
      //         Positioned(
      //           top: -28,
      //           left: 0,
      //           right: 0,
      //           child: Center(
      //             child: Container(
      //               margin: const EdgeInsets.symmetric(vertical: 12),
      //               width: 48,
      //               height: 8,
      //               decoration: BoxDecoration(
      //                 color: const Color(0xffEBEBEB),
      //                 borderRadius: BorderRadius.circular(24),
      //               ),
      //             ),
      //           ),
      //         ),
      //
      //       ],
      //     );
      //   },
      // );
    }
  }
}

class CancelConfirmBottomSheet extends ConsumerStatefulWidget {
  final BuildContext context;
  final int bookingId;
  final VoidCallback? onBookingCanceled;

  const CancelConfirmBottomSheet({
    required this.context,
    required this.bookingId,
    this.onBookingCanceled,
    super.key,
  });

  @override
  ConsumerState<CancelConfirmBottomSheet> createState() => _CancelBottomSheetState();

  void show() {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    if (kIsWeb && isDesktopView) {
      // Show web dialog for desktop web platform
      showDialog(
        context: context,
        builder: (context) => CancellationConfirmationWebDialog(
          bookingId: bookingId,
          onBookingCanceled: onBookingCanceled,
        ),
      );
    } else {
      // Show bottom sheet for mobile/tablet

      CommonBarModelSheet.show(
        context: context,
        child: this
      );

      //     showModalBottomSheet(
      //   context: context,
      //   shape: const RoundedRectangleBorder(
      //     borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      //   ),
      //   builder: (context) {
      //     return Stack(
      //       clipBehavior: Clip.none,
      //       children: [
      //         Positioned(
      //           top: -28,
      //           left: 0,
      //           right: 0,
      //           child: Center(
      //             child: Container(
      //               margin: const EdgeInsets.symmetric(vertical: 12),
      //               width: 48,
      //               height: 8,
      //               decoration: BoxDecoration(
      //                 color: const Color(0xffEBEBEB),
      //                 borderRadius: BorderRadius.circular(24),
      //               ),
      //             ),
      //           ),
      //         ),
      //         this,
      //       ],
      //     );
      //   },
      // );
    }
  }
}

class _CancelBottomSheetState extends ConsumerState<CancelConfirmBottomSheet> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _cancelBooking() async {
    _isLoadingNotifier.value = true;

    try {
      final result = await ref.read(taskRepositoryProvider).cancelBookingApi(
        bookingId: widget.bookingId,
      );

      result.fold(
            (failure) {
          _showErrorMessage('Failed to cancel booking: ${failure.message}');
        },
            (success) {
          if (success.success == true) {
            Navigator.of(context).pop();
            CancellationSuccessModal.show(context, success);
            ref.invalidate(bookingConfirmedProvider(widget.bookingId));
            ref.invalidate(getServiceBookingDetailsProvider(widget.bookingId));
            Future.delayed(const Duration(milliseconds: 100), () {
              widget.onBookingCanceled?.call();
            });
          } else {
            _showErrorMessage(success.message ?? 'Failed to cancel booking');
          }
        },
      );
    } catch (e) {
      _showErrorMessage('An error occurred: ${e.toString()}');
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }


  @override
  Widget build(BuildContext context) {
    return SymmetricPadding(
      vertical: 24,
      horizontal: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Why?🥺',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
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
          verticalSpaceRegular,
          Text(
            'Our cancellation policy:',
            style: appTextTheme.titleSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          Text(
            "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceRegular,
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (context) => const CancellationPolicySheet(),
              );
            },
            child: Text(
              'Learn more',
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
          verticalSpaceRegular,
          SizedBox(
            width: double.infinity,
            child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () async {
                      await _cancelBooking();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.red,
                        strokeWidth: 2.0,
                      ),
                    )
                        : Text(
                      'Cancel booking',
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: Colors.red,
                        fontSize: kIsWeb ? 16 : 16.sp,
                      ),
                    ),
                  );
                }),
          ),
        ],
      ),
    );
  }
}
