import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class  BillingSectionWeb extends StatelessWidget {
  const BillingSectionWeb({super.key});

  @override
  Widget build(BuildContext context) {
    return  Column(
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
              Text("Billing",style: appTextTheme.titleMedium?.copyWith(color: AppColors.primary),),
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
                    '₹ 500',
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
                    '₹ 350',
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
                  Text('BMT Club discount',
                      style: appTextTheme.titleSmall),
                  Text(
                      '- ₹123',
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
                      '- ₹250',
                      style: appTextTheme.titleSmall),
                ],
              ),
              verticalSpaceRegular,
              const Divider(height: 0,
                color: Color(0xffCACACA),),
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
                        '₹ 384',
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
