import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class BillingSectionWeb extends ConsumerWidget {
  const BillingSectionWeb({super.key});

  double _getCouponDiscount(BookingData bookingData) {
    if (bookingData.priceBreakdown?.items == null) return 0.0;
    
    double totalCouponDiscount = 0.0;
    for (final item in bookingData.priceBreakdown!.items!) {
      if (item.discountType == "COUPON" && item.discountAmount != null) {
        totalCouponDiscount += item.discountAmount!;
      }
    }
    return totalCouponDiscount;
  }

  double _getOtherDiscounts(BookingData bookingData) {
    if (bookingData.priceBreakdown?.items == null) return 0.0;
    
    double totalOtherDiscounts = 0.0;
    for (final item in bookingData.priceBreakdown!.items!) {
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingData = ref.watch(bookingProvider);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: const Color(0xffF2F2F2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Billing",
                style: appTextTheme.titleMedium
                    ?.copyWith(color: AppColors.primary),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total of all tasks',
                    style: appTextTheme.bodySmall?.copyWith(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    '₹ ${bookingData.priceBreakdown?.subtotal?.toStringAsFixed(0)}',
                    style: appTextTheme.bodySmall?.copyWith(
                      fontSize: 16,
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
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    '₹ ${bookingData.priceBreakdown?.taxes?.toStringAsFixed(0)}',
                    style: appTextTheme.bodySmall?.copyWith(
                      fontSize: 16,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              verticalSpaceSmall,
              // Show coupon discount if available
              if (_getCouponDiscount(bookingData) > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Coupon discount',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    Text('- ₹ ${_getCouponDiscount(bookingData).toStringAsFixed(0)}',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                verticalSpaceSmall,
              ],
              // Show other discounts (addon, service, package discounts) if available
              if (_getOtherDiscounts(bookingData) > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Item discount',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    Text('- ₹ ${_getOtherDiscounts(bookingData).toStringAsFixed(0)}',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                verticalSpaceSmall,
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    bookingData.priceBreakdown?.items?.any((item) => item.isMembershipDiscount == true) ?? false
                        ? 'BMT Club discount'
                        : 'General discount',
                    style: appTextTheme.titleSmall,
                  ),
                  Builder(
                    builder: (context) {
                      final hasMembershipDiscount = bookingData.priceBreakdown?.items?.any((item) => item.isMembershipDiscount == true) ?? false;
                      final discountAmount = hasMembershipDiscount
                          ? bookingData
                              .priceBreakdown?.totalMembershipDiscountAvailed
                          : bookingData.priceBreakdown
                              ?.totalNonMembershipDiscountAvailed;

                      return Text(
                        (discountAmount != null && discountAmount > 0)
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
                  Text('BMT Wallet Balance', style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      )),
                  Text(
                      bookingData.priceBreakdown?.walletDeduction != null &&
                              bookingData.priceBreakdown!.walletDeduction! > 0
                          ? '- ₹ ${bookingData.priceBreakdown?.walletDeduction!.toStringAsFixed(0)}'
                          : '₹ ${bookingData.priceBreakdown?.walletDeduction?.toStringAsFixed(0) ?? '0'}',
                      style: appTextTheme.titleSmall?.copyWith(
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
                    bookingData.priceBreakdown?.discountTotal != null &&
                            (bookingData.priceBreakdown?.discountTotal ?? 0) > 0
                        ? '- ₹ ${bookingData.priceBreakdown?.discountTotal!.toStringAsFixed(0)}'
                        : '- ₹ ${bookingData.priceBreakdown?.discountTotal?.toStringAsFixed(0) ?? '0'}',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              verticalSpaceRegular,
              const Divider(
                height: 0,
                color: Color(0xffCACACA),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "To Pay",
                    style:
                        appTextTheme.titleSmall?.copyWith(color: Colors.black),
                  ),
                  Row(
                    children: [
                      Text(
                        '₹ ${bookingData.priceBreakdown?.toPay?.toStringAsFixed(0) ?? '0'}',
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: Colors.black),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
      ],
    );
  }
}
