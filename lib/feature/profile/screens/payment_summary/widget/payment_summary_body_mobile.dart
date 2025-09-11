import 'package:bookmytask/feature/profile/provider/post_booking_addons_pricing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/custom_checkbox.dart';
import '../../../../../core/widgets/gradient_text_widget.dart';
import '../../../provider/fetch_wallet_balance_provider.dart';
import '../../../service/profile_service.dart';

class PaymentSummaryMobileBody extends ConsumerStatefulWidget {
  const PaymentSummaryMobileBody({required this.bookingId, super.key});
  final int bookingId;

  @override
  ConsumerState<PaymentSummaryMobileBody> createState() =>
      _PaymentSummaryMobileBodyState();
}

class _PaymentSummaryMobileBodyState
    extends ConsumerState<PaymentSummaryMobileBody> {
  bool _isBillingExpanded = false;
  bool _isPaymentOptionsExpanded = false;
  String? _selectedPaymentMethod;
  bool _isLoading = false;
  bool _useWallet = false;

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
      await ref.read(profileServiceProvider).initiateFinalPayment(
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

  void _copyBookingId(String bookingId) {
    Clipboard.setData(ClipboardData(text: bookingId));
    _showToast('Booking ID copied to clipboard', isSuccess: true);
  }

  @override
  Widget build(BuildContext context) {
    final pricing = ref.watch(fetchPostBookingPriceProvider(widget.bookingId));

    return pricing.when(
      data: (pricingData) {
        final items = pricingData.breakdown?.items ?? [];
        final subtotal = pricingData.breakdown?.subtotal ?? 0.0;
        final taxes = pricingData.breakdown?.taxes ?? 0.0;
        final discounts = pricingData.breakdown?.discounts ?? 0.0;
        final finalAmount = pricingData.breakdown?.toPay ?? 0.0;
        final totalMembershipDiscount =
            pricingData.breakdown?.totalMembershipDiscountAvailed ?? 0.0;
        final totalNonMembershipDiscount =
            pricingData.breakdown?.totalNonMembershipDiscountAvailed ?? 0.0;
        final totalHappyHourDiscount =
            pricingData.breakdown?.totalHappyHourDiscountAvailed ?? 0.0;
        final pendingAmount =
            pricingData.paymentSummary?.totalPendingAmount ?? 0.0;

        // Calculate paid and pending amounts
        double paidAmount = 0.0;
        double pendingAmountFromItems = 0.0;
        for (var item in items) {
          if (item.paymentStatus == 'paid') {
            paidAmount += (item.amount ?? 0.0) + (item.taxes ?? 0.0);
          } else {
            pendingAmountFromItems +=
                (item.amount ?? 0.0) + (item.taxes ?? 0.0);
          }
        }

        return Column(
          children: [
            verticalSpaceMedium,
            // Header
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios, size: 15),
                  ),
                  Text(
                    "Payment Summary",
                    style: appTextTheme.titleSmall
                        ?.copyWith(fontSize: 18, color: AppColors.primary),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: _refreshPaymentSummary,
                    child: const Icon(Icons.refresh,
                        size: 24, color: Color(0xff6A6A6A)),
                  ),
                ],
              ),
            ),
            verticalSpaceRegular,

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Service Items
                      if (items.isNotEmpty) ...[
                        ...items
                            .map((item) => _buildServiceContainer(item))
                            .toList(),
                        verticalSpaceMedium,
                        // Billing Section
                        _buildBillingCard(
                          subtotal: subtotal,
                          taxes: taxes,
                          discounts: discounts,
                          totalMembershipDiscount: totalMembershipDiscount,
                          totalNonMembershipDiscount:
                              totalNonMembershipDiscount,
                          totalHappyHourDiscount: totalHappyHourDiscount,
                          finalAmount: finalAmount,
                          pendingAmount: pendingAmount,
                          paidAmount: paidAmount,
                          pendingAmountFromItems: pendingAmountFromItems,
                        ),
                        verticalSpaceMedium,
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(32),
                          child: Text(
                            "No payment items found",
                            style: appTextTheme.bodyMedium?.copyWith(
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // Payment Button Section - Fixed at bottom
            _buildPaymentButton(pendingAmount),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(32),
        child: Text(
          "Error loading payment details: $error",
          style: appTextTheme.bodyMedium?.copyWith(
            color: Colors.red,
          ),
        ),
      ),
    );
  }

  Widget _buildServiceContainer(dynamic item) {
    final isPaid = item.paymentStatus == 'paid';
    final serviceName = item.name ?? 'Unknown Service';
    final serviceType = item.type?.toUpperCase() ?? 'SERVICE';
    final amount = item.amount?.toStringAsFixed(2) ?? '0.00';
    final referenceId = item.referenceId ?? '';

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                size: 20,
                Icons.electrical_services,
                color: Color(0xFFD9D9D9),
              ),
              horizontalSpaceSmall,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          serviceName,
                          style: appTextTheme.titleSmall?.copyWith(
                            fontSize: 16,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          "₹$amount",
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceSmall,
                    Text(
                      "$serviceType  |  1 hour",
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    verticalSpaceSmall,
                    const Divider(
                      height: 0,
                      color: Color(0XFFD9D9D9),
                    ),
                    verticalSpaceSmall,
                    Row(
                      children: [
                        Text(
                          "Booking ID: $referenceId",
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                          ),
                        ),
                        horizontalSpaceTiny,
                        InkWell(
                          onTap: () => _copyBookingId(referenceId.toString()),
                          child: const Icon(
                            Icons.copy,
                            size: 14,
                            color: AppColors.secondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isPaid ? "Paid" : "To be paid",
                          style: appTextTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceSmall,
                    const Divider(
                      height: 0,
                      color: Color(0XFFD9D9D9),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillingCard({
    required double subtotal,
    required double taxes,
    required double discounts,
    required double totalMembershipDiscount,
    required double totalNonMembershipDiscount,
    required double totalHappyHourDiscount,
    required double finalAmount,
    required double pendingAmount,
    required double paidAmount,
    required double pendingAmountFromItems,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Billing',
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: AppColors.primary),
              ),
              if (discounts > 0)
                _buildDiscountContainer(
                  membershipDiscount: totalMembershipDiscount,
                  nonMembershipDiscount: totalNonMembershipDiscount,
                ),
            ],
          ),
          verticalSpaceRegular,
          if (_isBillingExpanded) ...[
            const Divider(
              color: AppColors.secondary,
              height: 0,
            ),
            verticalSpaceRegular,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Billing breakdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total of all tasks',
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      '₹ ${subtotal.toStringAsFixed(0)}',
                      style: appTextTheme.headlineSmall?.copyWith(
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
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: Colors.black,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    Text(
                      '₹ ${taxes.toStringAsFixed(0)}',
                      style: appTextTheme.headlineSmall?.copyWith(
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
                        style: appTextTheme.titleSmall?.copyWith(fontSize: 14),
                      ),
                      Text(
                        '- ₹ ${totalMembershipDiscount.toStringAsFixed(0)}',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                // Wallet balance display
                Consumer(
                  builder: (context, ref, child) {
                    final walletBalanceAsync =
                        ref.watch(walletBalanceProvider);
                    return walletBalanceAsync.when(
                      data: (wallet) {
                        final walletBalance = wallet.balance ?? 0.0;
                        if (walletBalance > 0) {
                          return Column(
                            children: [
                              verticalSpaceSmall,
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('BMT Wallet Balance',
                                      style: appTextTheme.titleSmall?.copyWith(fontSize: 14)),
                                  Text(
                                      '₹ ${walletBalance.toStringAsFixed(0)}',
                                    style: appTextTheme.headlineSmall?.copyWith(
                                      color: AppColors.primary,
                                    ),)
                                ],
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (error, stack) => const SizedBox.shrink(),
                    );
                  },
                ),
              ],
            ),
          ],


          // Summary section (always visible)
          Column(
            children: [
              verticalSpaceRegular,
              const Divider(
                height: 0,
                color: AppColors.secondary,
              ),
              verticalSpaceRegular,

              // Paid amount (only if there are paid items)
              if (paidAmount > 0) ...[
                InkWell(
                  onTap: () {
                    setState(() {
                      _isBillingExpanded = !_isBillingExpanded;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Paid",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: Colors.black,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '₹ ${paidAmount.toStringAsFixed(0)}',
                            style: appTextTheme.titleSmall?.copyWith(
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isBillingExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                verticalSpaceSmall,
              ],

              // Amount due / To Pay (only if there are pending items)
              if (pendingAmount > 0) ...[
                InkWell(
                  onTap: () {
                    setState(() {
                      _isBillingExpanded = !_isBillingExpanded;
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _isBillingExpanded ? "To Pay" : "Amount due",
                        style: appTextTheme.titleSmall?.copyWith(
                          color: Colors.black,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            '₹ ${pendingAmount.toStringAsFixed(0)}',
                            style: appTextTheme.titleSmall?.copyWith(
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            _isBillingExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.grey,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountContainer({
    required double membershipDiscount,
    required double nonMembershipDiscount,
  }) {
    final isMembershipDiscount = membershipDiscount > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: isMembershipDiscount
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                    Color(0xff61007D),
                    Color(0xffB000E3),
                  ])
            : null,
        color: isMembershipDiscount ? null : Colors.grey[300],
        borderRadius: BorderRadius.circular(5),
      ),
      child: GradientText(
        text: isMembershipDiscount
            ? "You saved ₹${membershipDiscount.toStringAsFixed(0)} with BMT club! "
            : "You saved ₹${nonMembershipDiscount.toStringAsFixed(0)}! ",
        style: appTextTheme.titleSmall!.copyWith(
          fontSize: 14,
          decorationColor: const Color(0xFFF8AF3C),
        ),
        gradientColors: const [
          Color(0xFFFFEA75),
          Color(0xFFFEE66C),
          Color(0xFFFDD84E),
          Color(0xFFF8AF3C),
          Color(0xFFBD7611),
        ],
      ),
    );
  }

  Widget _buildPaymentButton(double pendingAmount) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -16,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              height: 8,
              width: 48,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  color: Color(0xffEBEBEB)),
            ),
          ),
        ),
        verticalSpaceSmall,
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(16), topLeft: Radius.circular(16)),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Show "All paid!" when all payments are completed
              if (pendingAmount <= 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 24),
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: const Color(0xffCACACA)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    width: double.infinity,
                    child: Center(
                      child: Text(
                        "All paid!",
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              // Expandable payment options (shown above when expanded) - only when there are pending payments
              if (pendingAmount > 0 && _isPaymentOptionsExpanded) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      verticalSpaceMedium,
                      _buildPaymentOption(
                        path: SvgPaths.creditCard,
                        title: "Pay online",
                        isSelected: _selectedPaymentMethod == "Pay online",
                      ),
                      // verticalSpaceRegular,
                      // _buildPaymentOption(
                      //   path: SvgPaths.payments,
                      //   title: "Pay on arrival",
                      //   isSelected: _selectedPaymentMethod == "Pay on arrival",
                      // ),
                      verticalSpaceRegular,
                      Consumer(
                        builder: (context, ref, child) {
                          final walletBalanceAsync =
                              ref.watch(walletBalanceProvider);
                          return walletBalanceAsync.when(
                            data: (wallet) {
                              final walletBalance = wallet.balance ?? 0.0;
                              if (walletBalance <= 0) {
                                return const SizedBox.shrink();
                              }
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xffFFBB00),
                                      Color(0xffFF9800)
                                    ],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    CustomCheckbox(
                                      size: 18,
                                      activeBorderColor: Colors.white,
                                      inactiveBorderColor: Colors.white,
                                      activeColor: Colors.transparent,
                                      inactiveColor: Colors.transparent,
                                      value: _useWallet,
                                      onChanged: (value) {
                                        setState(() {
                                          _useWallet = value ?? false;
                                        });
                                      },
                                    ),
                                    horizontalSpaceSmall,
                                    Text(
                                      "Use your wallet balance of ₹${walletBalance.toStringAsFixed(0)}",
                                      style: appTextTheme.labelMedium
                                          ?.copyWith(color: Colors.white),
                                    )
                                  ],
                                ),
                              );
                            },
                            loading: () => const SizedBox.shrink(),
                            error: (error, stack) => const SizedBox.shrink(),
                          );
                        },
                      )
                    ],
                  ),
                ),
                verticalSpaceMedium,
                const Divider(
                  height: 1,
                  color: Color(0xffCACACA),
                ),
              ],
              // Main payment section - only when there are pending payments
              if (pendingAmount > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _isPaymentOptionsExpanded =
                                  !_isPaymentOptionsExpanded;
                            });
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.payment,
                                color: AppColors.orangeColor,
                                size: 28,
                              ),
                              horizontalSpaceSmall,
                              Text(
                                _selectedPaymentMethod ?? "Pay online",
                                style: appTextTheme.labelMedium?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                              horizontalSpaceTiny,
                              Icon(
                                _isPaymentOptionsExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: const Color(0xffD9D9D9),
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Pay button
                      ElevatedButton(
                        onPressed: _isLoading ? null : _initiatePayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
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
                                "Pay ₹${pendingAmount.toStringAsFixed(0)}",
                                style: appTextTheme.bodyMedium?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String path,
    bool isSelected = false,
  }) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = title;
          _isPaymentOptionsExpanded = false;
        });
      },
      child: Row(
        children: [
          SvgPicture.asset(
            path,
            height: 16,
            width: 16,
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Text(
              title,
              style: appTextTheme.labelMedium?.copyWith(
                color: AppColors.secondary,
              ),
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            color: Color(0xffD9D9D9),
            size: 16,
          ),
        ],
      ),
    );
  }
}
