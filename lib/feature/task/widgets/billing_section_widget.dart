import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class BillingSection extends ConsumerStatefulWidget {
  const BillingSection({required this.breakDownPrice, super.key});
  final BreakDownPrice breakDownPrice;

  @override
  ConsumerState<BillingSection> createState() => _BillingSectionState();
}

class _BillingSectionState extends ConsumerState<BillingSection> {
  bool _isExpanded = false;

  double _getCouponDiscount() {
    if (widget.breakDownPrice.items == null) return 0.0;

    double totalCouponDiscount = 0.0;
    for (final item in widget.breakDownPrice.items!) {
      if (item.discountType == "COUPON" && item.discountAmount != null) {
        totalCouponDiscount += item.discountAmount!;
      }
    }
    return totalCouponDiscount;
  }

  double _getMembershipFee() {
    if (widget.breakDownPrice.items == null) return 0.0;

    double membershipFee = 0.0;
    for (final item in widget.breakDownPrice.items!) {
      if (item.type == "membership" && item.amount != null) {
        membershipFee += item.amount!;
      }
    }
    return membershipFee;
  }

  double _getOtherDiscounts() {
    if (widget.breakDownPrice.items == null) return 0.0;

    double totalOtherDiscounts = 0.0;
    for (final item in widget.breakDownPrice.items!) {
      // Exclude coupon discounts and membership discounts from item discounts
      if (item.discountType != "COUPON" &&
          item.discountType != null &&
          item.discountAmount != null &&
          item.discountAmount! > 0 &&
          item.isMembershipDiscount != true) {
        totalOtherDiscounts += item.discountAmount!;
      }
    }
    return totalOtherDiscounts;
  }

  Widget _savingsBannerWidget() {
    // Check if any item has membership discount
    final hasMembershipDiscount = widget.breakDownPrice.items
            ?.any((item) => item.isMembershipDiscount == true) ??
        false;
    final discountAmount = hasMembershipDiscount
        ? widget.breakDownPrice.totalMembershipDiscountAvailed
        : widget.breakDownPrice.totalNonMembershipDiscountAvailed;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Billing',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        if (discountAmount != null && discountAmount > 0)
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: hasMembershipDiscount
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                            Color(0xff61007D),
                            Color(0xffB000E3),
                          ])
                    : null,
                color: hasMembershipDiscount ? null : Colors.grey[300],
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                hasMembershipDiscount
                    ? "You saved ₹${discountAmount.toStringAsFixed(0)} with BMT club! "
                    : "You saved ₹${discountAmount.toStringAsFixed(0)}! ",
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: 15,
                  decorationColor: const Color(0xFFF8AF3C),
                  foreground: hasMembershipDiscount
                      ? (Paint()
                        ..shader = const LinearGradient(
                          colors: [
                            Color(0xFFFFEA75),
                            Color(0xFFFEE66C),
                            Color(0xFFFDD84E), // #FDD84E
                            Color(0xFFF8AF3C), // #F8AF3C
                            Color(0xFFBD7611), // #BD7611
                          ],
                          stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                        ).createShader(
                          const Rect.fromLTWH(0.0, 0.0, 400.0, 300.0),
                        ))
                      : null,
                  color: hasMembershipDiscount ? null : Colors.black87,
                ),
              ))
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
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
                    _savingsBannerWidget(),
                    verticalSpaceRegular,
                    const Divider(
                      color: AppColors.secondary,
                    ),
                    verticalSpaceRegular,
                    if (_isExpanded)
                      Column(
                        children: [
                          verticalSpaceRegular,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total of all tasks',
                                style: appTextTheme.bodySmall?.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                '₹ ${widget.breakDownPrice.subtotal?.toStringAsFixed(0)}',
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
                                '₹ ${widget.breakDownPrice.taxes?.toStringAsFixed(0)}',
                                style: appTextTheme.bodySmall?.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          // Show coupon discount only if there's a discount
                          if (_getCouponDiscount() > 0) ...[
                            verticalSpaceSmall,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Coupon discount',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  '- ₹ ${_getCouponDiscount().toStringAsFixed(0)}',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          // Show membership fee if user is adding membership
                          if (_getMembershipFee() > 0) ...[
                            verticalSpaceSmall,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'BMT Club Membership',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  '₹ ${_getMembershipFee().toStringAsFixed(0)}',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          // Show other discounts (addon, service, package discounts) only if there's a discount
                          if (_getOtherDiscounts() > 0) ...[
                            verticalSpaceSmall,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Item discount',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                                Text(
                                  '- ₹ ${_getOtherDiscounts().toStringAsFixed(0)}',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          verticalSpaceSmall,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.breakDownPrice.items?.any((item) =>
                                            item.isMembershipDiscount ==
                                            true) ??
                                        false
                                    ? 'BMT Club discount'
                                    : 'General discount',
                                style: appTextTheme.titleSmall,
                              ),
                              Builder(
                                builder: (context) {
                                  final hasMembershipDiscount =
                                      widget.breakDownPrice.items?.any((item) =>
                                              item.isMembershipDiscount ==
                                              true) ??
                                          false;
                                  final discountAmount = hasMembershipDiscount
                                      ? widget.breakDownPrice
                                          .totalMembershipDiscountAvailed
                                      : widget.breakDownPrice
                                          .totalNonMembershipDiscountAvailed;

                                  return Text(
                                    (discountAmount != null &&
                                            discountAmount > 0)
                                        ? '- ₹ ${discountAmount.toStringAsFixed(0)}'
                                        : '₹ 0',
                                    style: appTextTheme.titleSmall,
                                  );
                                },
                              ),
                            ],
                          ),
                          verticalSpaceSmall,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('BMT Wallet Balance',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  )),
                              Text(
                                  widget.breakDownPrice.walletDeduction !=
                                              null &&
                                          widget.breakDownPrice
                                                  .walletDeduction! >
                                              0
                                      ? '- ₹ ${widget.breakDownPrice.walletDeduction!.toStringAsFixed(0)}'
                                      : '₹ ${widget.breakDownPrice.walletDeduction?.toStringAsFixed(0) ?? '0'}',
                                  style: appTextTheme.bodySmall?.copyWith(
                                    color: Colors.black,
                                  )),
                            ],
                          ),
                          verticalSpaceSmall,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Total discount',
                                style: appTextTheme.bodySmall?.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                              Text(
                                widget.breakDownPrice.discountTotal != null &&
                                        widget.breakDownPrice.discountTotal! > 0
                                    ? '- ₹ ${widget.breakDownPrice.discountTotal!.toStringAsFixed(0)}'
                                    : '- ₹ ${widget.breakDownPrice.discountTotal?.toStringAsFixed(0) ?? '0'}',
                                style: appTextTheme.bodySmall?.copyWith(
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceSmall,
                          const Divider(
                            color: AppColors.secondary,
                          ),
                        ],
                      ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded = !_isExpanded;
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "To Pay",
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: Colors.black),
                          ),
                          Row(
                            children: [
                              Text(
                                '₹ ${widget.breakDownPrice.toPay ?? 0}',
                                style: appTextTheme.bodySmall
                                    ?.copyWith(color: Colors.black),
                              ),
                              Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
      ],
    );
  }
}
