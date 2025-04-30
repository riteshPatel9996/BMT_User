import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../models/addons_model.dart';
import '../providers/booking_notifier.dart';

class BillingSection extends ConsumerStatefulWidget {
  const BillingSection({required this.breakDownPrice, super.key});
  final BreakDownPrice breakDownPrice;

  @override
  ConsumerState<BillingSection> createState() => _BillingSectionState();
}

class _BillingSectionState extends ConsumerState<BillingSection> {
  bool _isExpanded = false;

  Widget _savingsBannerWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Billing',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xff61007D),
                    Color(0xffB000E3),
                  ]),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Text(
              "You saved ₹${widget.breakDownPrice.discountTotal?.toStringAsFixed(0)} with BMT club! ",
              style: appTextTheme.titleSmall?.copyWith(
                fontSize: 15,
                decorationColor: const Color(0xFFF8AF3C),
                foreground: Paint()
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
                  ),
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
                          verticalSpaceSmall,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('BMT Club discount',
                                  style: appTextTheme.titleSmall),
                              Text(
                                  '- ₹ ${widget.breakDownPrice.discountTotal?.toStringAsFixed(0)}',
                                  style: appTextTheme.titleSmall),
                            ],
                          ),
                          verticalSpaceSmall,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('BMT Wallet Balance',
                                  style: appTextTheme.titleSmall),
                              Text(
                                  widget.breakDownPrice.walletDeduction != null && widget.breakDownPrice.walletDeduction! > 0 
                                      ? '- ₹ ${widget.breakDownPrice.walletDeduction!.toStringAsFixed(0)}'
                                      : '₹ ${widget.breakDownPrice.walletDeduction?.toStringAsFixed(0) ?? '0'}',
                                  style: appTextTheme.titleSmall),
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
