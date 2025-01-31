import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class BillingSection extends StatelessWidget {
  const BillingSection({super.key});

  Widget _savingsBannerWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Billing',
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
          child: FittedBox(child: SvgPicture.asset(SvgPaths.youSaved300)),
        )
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
                    Row(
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
                              '₹ 500',
                              style: appTextTheme.bodySmall
                                  ?.copyWith(color: Colors.black),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 24,
                            ),
                          ],
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceMedium,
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
                          '₹ 500',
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
                          '₹ 350',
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
                        Text('BMT Club dicount',
                            style: appTextTheme.titleSmall),
                        Text('- ₹ 300', style: appTextTheme.titleSmall),
                      ],
                    ),
                    verticalSpaceSmall,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('BMT Wallet Balance',
                            style: appTextTheme.titleSmall),
                        Text('- ₹ 250', style: appTextTheme.titleSmall),
                      ],
                    ),
                    verticalSpaceRegular,
                    const Divider(
                      color: AppColors.secondary,
                    ),
                    verticalSpaceRegular,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('To Pay',
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.black)),
                        Row(
                          children: [
                            Text(
                              '₹ 500',
                              style: appTextTheme.labelMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_up,
                              size: 24,
                            ),
                          ],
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
    );
  }
}
