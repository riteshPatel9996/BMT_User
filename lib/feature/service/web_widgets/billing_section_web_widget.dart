import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/utility/app_utiles.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';


// Its is used as a common Billing in mobile for web i need to test first
class BillingDetails extends StatelessWidget {
  const BillingDetails(
      {super.key, required this.priceBreakdown,this.title, this.isShowPay = false});
  final BreakDownPrice priceBreakdown;
  final bool isShowPay;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return BillingSectionWeb(breakDownPrice: priceBreakdown,title:title ,);
  }
}


class BillingSectionWeb extends StatefulWidget {
  const BillingSectionWeb({required this.breakDownPrice,this.title, super.key});
  final BreakDownPrice breakDownPrice;
  final String? title;

  @override
  State<BillingSectionWeb> createState() => _BillingSectionWebState();
}

class _BillingSectionWebState extends State<BillingSectionWeb> {
  bool _isExpanded = false;

  double get _coupon {
    final items = widget.breakDownPrice.items ?? [];
    return items
        .where((e) => e.discountType == "COUPON")
        .fold(0.0, (s, e) => s + (e.discountAmount ?? 0));
  }

  double get _membershipFee {
    final items = widget.breakDownPrice.items ?? [];
    return items
        .where((e) => e.type == "membership")
        .fold(0.0, (s, e) => s + (e.amount ?? 0));
  }

  double get _otherDiscounts {
    final items = widget.breakDownPrice.items ?? [];
    return items
        .where((e) =>
            e.discountType != null &&
            e.discountType != "COUPON" &&
            e.discountAmount != null &&
            e.discountAmount! > 0 &&
            e.isMembershipDiscount != true)
        .fold(0.0, (s, e) => s + (e.discountAmount ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    final price = widget.breakDownPrice;

    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                savingsBanner(),
                verticalSpaceRegular,
                const Divider(color: AppColors.secondary),
                verticalSpaceSmall,
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 400),
                  firstChild: const SizedBox.shrink(),
                  secondChild: expandedDetails(),
                  crossFadeState: _isExpanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                ),
                InkWell(
                  onTap: () => setState(() => _isExpanded = !_isExpanded),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("To Pay",
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: Colors.black)),
                      Row(
                        children: [
                          Text(
                            "₹ ${AppUtils.formatPrice(price.toPay)}",
                            style: appTextTheme.bodySmall
                                ?.copyWith(color: Colors.black),
                          ),
                          Icon(_isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        verticalSpaceMedium,
      ],
    );
  }

  Widget priceRow(
    String label,
    String value, {
    FontWeight fontWeight = FontWeight.w400,
    Color labelColor = Colors.black,
    bool isNegative = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: appTextTheme.bodySmall?.copyWith(
            color: labelColor,
            fontWeight: fontWeight,
          ),
        ),
        Text(
          isNegative ? "- ₹ $value" : "₹ $value",
          style: appTextTheme.bodySmall?.copyWith(color: labelColor),
        ),
      ],
    );
  }

  Widget savingsBanner() {
    final membershipDiscount =
        widget.breakDownPrice.totalMembershipDiscountAvailed;
    final nonMembershipDiscount =
        widget.breakDownPrice.totalNonMembershipDiscountAvailed;
    final hasMembership = (membershipDiscount ?? 0) > 0;
    final amount = hasMembership ? membershipDiscount : nonMembershipDiscount;
    final billingTitle = widget.title ?? 'Billing'; // <-- USE HERE

    if (amount == null || amount <= 0) {
      return Text(billingTitle,
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary));
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(billingTitle,
                style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary)),
          ),
        ),
        Flexible(
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: hasMembership
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xff61007D), Color(0xffB000E3)],
                    )
                  : null,
              color: hasMembership ? null : Colors.grey[300],
              borderRadius: BorderRadius.circular(5),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                hasMembership
                    ? "You saved ₹${AppUtils.formatPrice(amount)} with BMT club!"
                    : "You saved ₹${AppUtils.formatPrice(amount)}!",
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: kIsWeb ? 15 : 15.sp,
                  color: hasMembership ? null : Colors.black87,
                  foreground: hasMembership
                      ? (Paint()
                        ..shader = const LinearGradient(
                          colors: [
                            Color(0xFFFFEA75),
                            Color(0xFFFEE66C),
                            Color(0xFFFDD84E),
                            Color(0xFFF8AF3C),
                            Color(0xFFBD7611),
                          ],
                        ).createShader(Rect.fromLTWH(0, 0, 400, 300)))
                      : null,
                ),
              ),
            ),
          ),
        )
      ],
    );
  }

  Widget expandedDetails() {
    final price = widget.breakDownPrice;
    return Column(
      children: [
        priceRow("Total of all tasks (incl. tax)",
            AppUtils.formatPrice(price.subtotal)),
        verticalSpaceSmall,
        _buildTaxRow(price),
        if (_coupon > 0) ...[
          verticalSpaceSmall,
          priceRow("Coupon discount", AppUtils.formatPrice(_coupon),
              isNegative: true),
        ],
        if (_membershipFee > 0) ...[
          verticalSpaceSmall,
          priceRow("BMT Club Membership", AppUtils.formatPrice(_membershipFee)),
        ],
        if (_otherDiscounts > 0) ...[
          verticalSpaceSmall,
          priceRow("Item discount", AppUtils.formatPrice(_otherDiscounts),
              isNegative: true),
        ],
        verticalSpaceSmall,
        priceRow(
          "BMT Club discount",
          AppUtils.formatPrice(price.totalMembershipDiscountAvailed ?? 0),
          isNegative: (price.totalMembershipDiscountAvailed ?? 0) > 0,
          labelColor: AppColors.primary,
          fontWeight: FontWeight.w500,
        ),
        verticalSpaceSmall,
        priceRow(
          "Total discount",
          AppUtils.formatPrice(price.discountTotal ?? 0),
          isNegative: (price.discountTotal ?? 0) > 0,
        ),
        verticalSpaceSmall,
        const Divider(color: AppColors.secondary),
      ],
    );
  }

  Widget _buildTaxRow(BreakDownPrice price) {
    final taxType = price.taxType;
    final gstPercentage = price.gstPercentage;

    if (taxType != null && taxType.isNotEmpty) {
      if (taxType == "IGST" && price.igst != null) {
        final percentageText = gstPercentage != null 
            ? "${gstPercentage.toStringAsFixed(0)}%" 
            : "";
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "IGST ($percentageText)",
              style: appTextTheme.bodySmall?.copyWith(
                color: Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              "₹ ${AppUtils.formatPrice(price.igst)}",
              style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
            ),
          ],
        );
      } else if (taxType == "CGST_SGST") {
        final halfPercentage = gstPercentage != null 
            ? (gstPercentage / 2).toStringAsFixed(0)
            : "9";
        final percentageText = "$halfPercentage%";
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "CGST ($percentageText)",
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  price.cgst != null ? "₹ ${AppUtils.formatPrice(price.cgst)}" : "",
                  style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
                ),
              ],
            ),
            verticalSpaceSmall,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "SGST ($percentageText)",
                  style: appTextTheme.bodySmall?.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Text(
                  price.sgst != null ? "₹ ${AppUtils.formatPrice(price.sgst)}" : "",
                  style: appTextTheme.bodySmall?.copyWith(color: Colors.black),
                ),
              ],
            ),
          ],
        );
      }
    }
    
    return priceRow(
      gstPercentage != null 
          ? "Taxes (${gstPercentage.toStringAsFixed(0)}%)" 
          : "Taxes (18%)",
      AppUtils.formatPrice(price.taxes),
    );
  }
}
