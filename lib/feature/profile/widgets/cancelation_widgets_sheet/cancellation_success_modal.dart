import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/model/cancel_boking_model.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class CancellationSuccessModal extends StatefulWidget {
  final BookingCancellationResponse response;

  const CancellationSuccessModal({
    super.key,
    required this.response,
  });

  @override
  State<CancellationSuccessModal> createState() => _CancellationSuccessModalState();

  static void show(
    BuildContext context,
    BookingCancellationResponse response,
  ) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    if (isDesktopView) {
      showDialog(
        context: context,
        builder: (context) => CancellationSuccessModal(response: response),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => CancellationSuccessModal(response: response),
      );
    }
  }
}

class _CancellationSuccessModalState extends State<CancellationSuccessModal> {
  late DraggableScrollableController _dragController;

  @override
  void initState() {
    super.initState();
    _dragController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    double initialSize = keyboardHeight > 0 ? 0.75 : 0.7;
    double maxSize = keyboardHeight > 0 ? 0.85 : 0.94;
    double minSize = keyboardHeight > 0 ? 0.7 : 0.4;

    if (isDesktopView) {
      return CommonWebModalSheet(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.4,
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          child: SingleChildScrollView(
            child: CancellationSuccessContent(
              scrollController: ScrollController(),
              dragController: _dragController,
              response: widget.response,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: DraggableScrollableSheet(
          controller: _dragController,
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          snap: true,
          snapSizes: keyboardHeight > 0
              ? [minSize, initialSize, maxSize]
              : [0.4, 0.7, 0.94],
          builder: (context, scrollController) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -28,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 48,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xffEBEBEB),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                CancellationSuccessContent(
                  scrollController: scrollController,
                  dragController: _dragController,
                  response: widget.response,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class CancellationSuccessContent extends StatelessWidget {
  final ScrollController scrollController;
  final DraggableScrollableController dragController;
  final BookingCancellationResponse response;

  const CancellationSuccessContent({
    super.key,
    required this.scrollController,
    required this.dragController,
    required this.response,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return Container(
      padding: isDesktopView ? null :const EdgeInsets.only(left: 16, right: 16, top: 24, bottom: 8),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            response.message ?? 'Booking cancelled successfully',
            style: appTextTheme.titleMedium,
          ),
          verticalSpaceRegular,
          
          // Booking Details
          _buildBookingDetails(),
          verticalSpaceMedium,
          
          // Cancellation Details
          if (response.cancellationDetails != null)
            _buildCancellationDetails(response.cancellationDetails!),
          
          verticalSpaceMedium,
          
          // Refund Details
          if (response.refundDetails != null)
            _buildRefundDetails(response.refundDetails!),
          
          verticalSpaceMedium,
          
          // Close Button
          _buildCloseButton(context),
        ],
      ),
    );
  }


  Widget _buildBookingDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking Details',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceTiny,
        _buildDetailRow('Booking ID', '${response.bookingId}'),
        _buildDetailRow('Cancellation ID', '${response.cancellationId}'),
      ],
    );
  }

  Widget _buildCancellationDetails(CancellationDetails details) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cancellation Details',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceTiny,
        _buildDetailRow(
          'Hours Before Booking',
          '${details.hoursBeforeBooking.toStringAsFixed(1)} hours',
        ),
        _buildDetailRow(
          'Total Cancellation Charge',
          '₹${details.totalCancellationCharge}',
        ),
        _buildDetailRow(
          'Refund Amount',
          '₹${details.refundAmount}',
        ),
        if (details.serviceBreakdown.isNotEmpty) ...[
          verticalSpaceSmall,
          Text(
            'Service Breakdown:',
            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceTiny,
          ...details.serviceBreakdown.map((service) => _buildServiceBreakdown(service)),
        ],
      ],
    );
  }

  Widget _buildServiceBreakdown(ServiceBreakdown service) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            service.serviceName,
            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.secondary),
          ),
          verticalSpaceTiny,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Original Amount:',
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
              ),
              Text(
                '₹${service.originalAmount}',
                style: appTextTheme.bodySmall,
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cancellation Charge:',
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
              ),
              Text(
                '₹${service.cancellationCharge}',
                style: appTextTheme.bodySmall,
              ),
            ],
          ),
          if (service.chargeDescription.isNotEmpty) ...[
            verticalSpaceTiny,
            Text(
              service.chargeDescription,
              style: appTextTheme.bodySmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRefundDetails(RefundDetails refund) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Refund Details',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceTiny,
        _buildDetailRow('Refund Method', refund.method.toUpperCase()),
        if (refund.walletRefund > 0)
          _buildDetailRow('Wallet Refund', '₹${refund.walletRefund}'),
        if (refund.razorpayRefund > 0) ...[
          _buildDetailRow('Razorpay Refund', '₹${refund.razorpayRefund}'),
          _buildDetailRow('Razorpay Refund ID', refund.razorpayRefundId),
        ],
      ],
    );
  }


  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: appTextTheme.bodySmall?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
          ),
          Text(
            value,
            style: appTextTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildCloseButton(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Colors.red),
          padding:  EdgeInsets.symmetric(vertical:isDesktopView ? 18 : 14 ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: () => Navigator.of(context).pop(),
        child: Text(
          'Close',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
      ),
    );
  }
}
