import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/provider/user_action_booking_provider.dart';
import 'package:bookmytask/feature/task/widgets/payment_processing_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../provider/post_booking_addons_pricing.dart';
import '../../../service/profile_service.dart';

class PaymentSummaryPage extends ConsumerStatefulWidget {
  const PaymentSummaryPage({
    required this.bookingId,
    super.key,
  });

  final int bookingId;

  @override
  ConsumerState<PaymentSummaryPage> createState() =>
      _PaymentSummaryPageState();
}

class _PaymentSummaryPageState extends ConsumerState<PaymentSummaryPage> {
  bool _isLoading = false;
  bool _useWallet = false;

  /// Manually refresh the payment summary
  void _refreshPaymentSummary() {
    ref.invalidate(fetchPostBookingPriceProvider(widget.bookingId));
    _showToast('Refreshing payment summary...', isSuccess: true);
  }

  void _showToast(String message, {bool isSuccess = false}) {
    Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        textColor: Colors.white,
        fontSize: 16.0);
  }

  Future<void> _initiatePayment() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Use ProfileService for final payment
      await ref
          .read(profileServiceProvider)
          .initiateFinalPayment(
            bookingId: widget.bookingId, 
            useWallet: _useWallet,
            context: context,
          );
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showToast('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pricing = ref.watch(fetchPostBookingPriceProvider(widget.bookingId));
    
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding(
          vertical: 16,
          horizontal: 16,
          child: pricing.when(
            data: (pricingData) {
              final items = pricingData.breakdown?.items ?? [];
              final subtotal = pricingData.breakdown?.subtotal ?? 0.0;
              final taxes = pricingData.breakdown?.taxes ?? 0.0;
              final discounts = pricingData.breakdown?.discounts ?? 0.0;
              final total = pricingData.breakdown?.total ?? 0.0;
              final finalAmount = pricingData.breakdown?.toPay ?? 0.0;
              final walletDeduction = pricingData.breakdown?.walletDeduction ?? 0.0;
              final totalMembershipDiscount = pricingData.breakdown?.totalMembershipDiscountAvailed ?? 0.0;
              final totalNonMembershipDiscount = pricingData.breakdown?.totalNonMembershipDiscountAvailed ?? 0.0;
              final totalHappyHourDiscount = pricingData.breakdown?.totalHappyHourDiscountAvailed ?? 0.0;
              final pendingAmount = pricingData.paymentSummary?.totalPendingAmount ?? 0.0;
              final hasPendingPayments = pricingData.paymentSummary?.hasPendingPayments ?? false;

              // Better logic to check if there are actually pending payments
              final hasAnyPendingItems = items.any((item) => item.paymentStatus != 'paid');
              final shouldShowPaymentButton = hasAnyPendingItems || pendingAmount > 0;
              final buttonText = shouldShowPaymentButton 
                  ? "Pay ₹${pendingAmount > 0 ? pendingAmount.toStringAsFixed(2) : 'Pending Amount'}"
                  : "All Payments Completed";

    

              return Column(
                children: [
                  // Header
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        "Payment Summary",
                        style: appTextTheme.titleMedium,
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: _refreshPaymentSummary,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.refresh, size: 20),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceMedium,

                  // Scrollable Content
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Items",
                            style: appTextTheme.titleSmall?.copyWith(
                              fontSize: 18,
                            ),
                          ),
                          verticalSpaceSmall,
                          
                          // Items list
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: items.length,
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF2F2F2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.name ?? 'Unknown Item',
                                                style: appTextTheme.titleSmall?.copyWith(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              verticalSpaceTiny,
                                              Row(
                                                children: [
                                                  Text(
                                                   "${item.type?.toUpperCase() ?? 'SERVICE'} : " ,
                                                    style: appTextTheme.displaySmall?.copyWith(
                                                      color: AppColors.secondary
                                                    ),
                                                  ),
                                                  Text(
                                                    item.paymentStatus == 'paid' ? 'PAID' : 'PENDING',
                                                    style: appTextTheme.displaySmall?.copyWith(
                                                        color:Colors.black
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Text(
                                          "₹${item.amount?.toStringAsFixed(2) ?? '0.00'}",
                                          style: appTextTheme.titleSmall?.copyWith(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    // Reference ID
                                    if (item.referenceId != null) ...[
                                      verticalSpaceTiny,
                                      Text(
                                        "Ref ID: ${item.referenceId}",
                                        style: appTextTheme.displaySmall?.copyWith(
                                            color: AppColors.secondary
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),

                          verticalSpaceMedium,

                          // Billing Section (following BillingSection design)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xffF2F2F2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Billing',
                                            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
                                          ),
                                          if (discounts > 0)
                                            Text(
                                              "You saved ₹${discounts.toStringAsFixed(0)}!",
                                              style: appTextTheme.titleSmall?.copyWith(
                                                fontSize: 15,
                                                color: Colors.black87,
                                              ),
                                            ),
                                        ],
                                      ),
                                      verticalSpaceRegular,
                                      const Divider(
                                        color: AppColors.secondary,
                                      ),
                                      verticalSpaceRegular,
                                      
                                      // Billing breakdown
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Total of all items',
                                            style: appTextTheme.bodySmall?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            '₹ ${subtotal.toStringAsFixed(0)}',
                                            style: appTextTheme.bodySmall?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Taxes',
                                            style: appTextTheme.bodySmall?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                          Text(
                                            '₹ ${taxes.toStringAsFixed(0)}',
                                            style: appTextTheme.bodySmall?.copyWith(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ],
                                      ),
                                      verticalSpaceSmall,
                                      
                                      // Discounts
                                      if (totalMembershipDiscount > 0)
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'BMT Club discount',
                                              style: appTextTheme.titleSmall,
                                            ),
                                            Text(
                                              '- ₹ ${totalMembershipDiscount.toStringAsFixed(0)}',
                                              style: appTextTheme.titleSmall,
                                            ),
                                          ],
                                        ),
                                      if (totalNonMembershipDiscount > 0)
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'General discount',
                                              style: appTextTheme.titleSmall,
                                            ),
                                            Text(
                                              '- ₹ ${totalNonMembershipDiscount.toStringAsFixed(0)}',
                                              style: appTextTheme.titleSmall,
                                            ),
                                          ],
                                        ),
                                      if (totalHappyHourDiscount > 0)
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'Happy Hour discount',
                                              style: appTextTheme.titleSmall,
                                            ),
                                            Text(
                                              '- ₹ ${totalHappyHourDiscount.toStringAsFixed(0)}',
                                              style: appTextTheme.titleSmall,
                                            ),
                                          ],
                                        ),
                                      
                                      // Wallet deduction
                                      if (walletDeduction > 0) ...[
                                        verticalSpaceSmall,
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text('BMT Wallet Balance',
                                                style: appTextTheme.titleSmall),
                                            Text(
                                                '- ₹ ${walletDeduction.toStringAsFixed(0)}',
                                                style: appTextTheme.titleSmall),
                                          ],
                                        ),
                                      ],
                                      
                                      verticalSpaceSmall,
                                      const Divider(
                                        color: AppColors.secondary,
                                      ),
                                      verticalSpaceSmall,
                                      
                                      // Final amount
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "To Pay",
                                            style: appTextTheme.titleSmall
                                                ?.copyWith(color: Colors.black),
                                          ),
                                          Text(
                                            '₹ ${finalAmount.toStringAsFixed(0)}',
                                            style: appTextTheme.bodySmall
                                                ?.copyWith(color: Colors.black),
                                          ),
                                        ],
                                      ),
                                      
                                      // Pending amount if any
                                      if (pendingAmount > 0) ...[
                                        verticalSpaceSmall,
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Pending Amount",
                                              style: appTextTheme.titleSmall
                                                  ?.copyWith(color: Colors.black),
                                            ),
                                            Text(
                                              '₹ ${pendingAmount.toStringAsFixed(0)}',
                                              style: appTextTheme.titleSmall
                                                  ?.copyWith(color: Colors.black, fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  verticalSpaceMedium,
                  
                  // Wallet checkbox
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: _useWallet,
                          onChanged: (value) {
                            setState(() {
                              _useWallet = value ?? false;
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                        Text(
                          "Use Wallet Money",
                          style: appTextTheme.headlineSmall?.copyWith(
                              fontSize: 16, color: Colors.black),
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceRegular,

                  // Payment Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading || !shouldShowPaymentButton ? null : _initiatePayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.0,
                                ),
                              ),
                            )
                          : Text(
                              buttonText,
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: Colors.white),
                            ),
                    ),
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Text("Error loading payment summary: $error"),
            ),
          ),
        ),
      ),
    );
  }
} 