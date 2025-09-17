import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/common_model_sheet.dart';
import '../../../task/providers/fetch_booking_confirmed.dart';
import '../../../task/repositories/task_repository.dart';
import '../../provider/get_user_service_bookings_provider.dart';
import 'cancelation_policy.dart';
import 'cancellation_success_modal.dart';
import '../contact_details_widget.dart';

class CancellationWebDialog extends ConsumerStatefulWidget {
  final int? bookingId;
  final VoidCallback? onReschedule;
  final VoidCallback? onBookingCanceled;

  const CancellationWebDialog({
    super.key,
    this.bookingId,
    this.onReschedule,
    this.onBookingCanceled,
  });

  @override
  ConsumerState<CancellationWebDialog> createState() => _CancellationWebDialogState();
}

class _CancellationWebDialogState extends ConsumerState<CancellationWebDialog> {
  @override
  Widget build(BuildContext context) {
    // This dialog is only used for desktop web
    return Material(
      type: MaterialType.transparency,
      child: _buildWebDialog(),
    );
  }

  Widget _buildWebDialog() {
    return CommonWebModalSheet(
      child: SizedBox(
        width: kIsWeb ? 500 : double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Why?🥺',
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontSize: kIsWeb ? 32 : 20,
              ),
            ),
            verticalSpaceMedium,
            // Content - same as modal sheet
            Text(
              'You can reschedule this booking as well.',
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontSize: kIsWeb ? 18 : 14,
              ),
            ),
            verticalSpaceRegular,
            Text(
              "However, if you prefer to cancel, you can. No worries, there won't be any charge.",
              style: appTextTheme.titleSmall?.copyWith(
                color: AppColors.primary,
                fontSize: kIsWeb ? 18 : 14,
              ),
            ),
            verticalSpaceRegular,
            const Divider(height: 0,color: Color(0xffCACACA),),
            verticalSpaceRegular,

            Text(
              'Our cancellation policy:',
              style: appTextTheme.titleSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                fontSize: kIsWeb ? 14 : 14,
              ),
            ),
            Text(
              "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                fontSize: kIsWeb ? 14 : 12,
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
                  fontSize: kIsWeb ? 14 : 12,
                ),
              ),
            ),
            verticalSpaceRegular,
            
            // Action buttons - same as modal sheet
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      if (widget.bookingId != null) {
                        showDialog(
                          context: context,
                          builder: (context) => CancellationConfirmationWebDialog(
                            bookingId: widget.bookingId!,
                            onBookingCanceled: widget.onBookingCanceled,
                          ),
                        );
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
                        color: const Color(0xffD70015),
                        fontSize: kIsWeb ? 18 : 14,
                      ),
                    ),
                  ),
                ),
                horizontalSpaceSmall,
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      if (widget.onReschedule != null) {
                        widget.onReschedule!();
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
                      style: appTextTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontSize: kIsWeb ? 24 : 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}

class CancellationConfirmationWebDialog extends ConsumerStatefulWidget {
  final int bookingId;
  final VoidCallback? onBookingCanceled;

  const CancellationConfirmationWebDialog({
    super.key,
    required this.bookingId,
    this.onBookingCanceled,
  });

  @override
  ConsumerState<CancellationConfirmationWebDialog> createState() => _CancellationConfirmationWebDialogState();
}

class _CancellationConfirmationWebDialogState extends ConsumerState<CancellationConfirmationWebDialog> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _cancelBooking() async {
    if (!mounted) return;
    
    _isLoadingNotifier.value = true;

    try {
      final result = await ref.read(taskRepositoryProvider).cancelBookingApi(
        bookingId: widget.bookingId,
      );

      if (!mounted) return;

      result.fold(
        (failure) {
          _showErrorMessage('Failed to cancel booking: ${failure.message}');
        },
        (success) {
          if (success.success == true) {
            // Close the current dialog first
            Navigator.of(context).pop();
            // Show success modal with detailed information
            CancellationSuccessModal.show(context, success);
            // Invalidate the providers to refresh booking data
            ref.invalidate(bookingConfirmedProvider(widget.bookingId));
            ref.invalidate(getServiceBookingDetailsProvider(widget.bookingId));
            // Call the callback if provided after a small delay
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                widget.onBookingCanceled?.call();
              }
            });
          } else {
            _showErrorMessage(success.message ?? 'Failed to cancel booking');
          }
        },
      );
    } catch (e) {
      _showErrorMessage('An error occurred: ${e.toString()}');
    } finally {
      if (mounted) {
        _isLoadingNotifier.value = false;
      }
    }
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // This dialog is only used for desktop web
    return Material(
      type: MaterialType.transparency,
      child: _buildWebDialog(),
    );
  }

  Widget _buildWebDialog() {
    return CommonWebModalSheet(
      child: SizedBox(
        width: kIsWeb ? 500 : double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Why? 🥺',
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontSize: kIsWeb ? 32 : 20,
              ),
            ),
            verticalSpaceMedium,
            Text(
              'Our cancellation policy:',
              style: appTextTheme.titleSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                fontSize: kIsWeb ? 14 : 14,
              ),
            ),
            Text(
              "You can cancel or reschedule for free if you do it more than 3 hours before the service or if a task man hasn't been assigned yet. If not, a fee will apply.",
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xFF6A6A6A),
                fontSize: kIsWeb ? 14 : 12,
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
                  fontSize: kIsWeb ? 14 : 12,
                ),
              ),
            ),
            verticalSpaceRegular,
            
            // Cancel button - same as modal sheet
            SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading ? null : _cancelBooking,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.symmetric(vertical: 18),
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
                              fontSize: kIsWeb ? 18 : 14,
                            ),
                          ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

}
