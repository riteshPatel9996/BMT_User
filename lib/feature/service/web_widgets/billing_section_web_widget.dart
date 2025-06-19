import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class BillingSectionWeb extends ConsumerWidget {
  const BillingSectionWeb({super.key});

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    bookingData.priceBreakdown?.discounts?.any((discount) =>
                                discount.isMembershipDiscount == true) ??
                            false
                        ? 'BMT Club discount'
                        : 'General discount',
                    style: appTextTheme.titleSmall,
                  ),
                  Builder(
                    builder: (context) {
                      final isMembership = bookingData.priceBreakdown?.discounts
                              ?.any((discount) =>
                                  discount.isMembershipDiscount == true) ??
                          false;
                      final discountAmount = isMembership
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
                  Text('BMT Wallet Balance', style: appTextTheme.titleSmall),
                  Text(
                      bookingData.priceBreakdown?.walletDeduction != null &&
                              bookingData.priceBreakdown!.walletDeduction! > 0
                          ? '- ₹ ${bookingData.priceBreakdown?.walletDeduction!.toStringAsFixed(0)}'
                          : '₹ ${bookingData.priceBreakdown?.walletDeduction?.toStringAsFixed(0) ?? '0'}',
                      style: appTextTheme.titleSmall),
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
