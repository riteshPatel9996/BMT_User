import 'package:flutter/material.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/paths.dart';
import '../../../core/provider/check_device_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/widgets/bmt_assurance_web_common.dart';
import '../../../core/widgets/conditional_padding.dart';
import '../../home/widgets/task_card.dart';

class UniqueFeaturesSection extends ConsumerWidget {
  final double maxWidth;

  const UniqueFeaturesSection({super.key, required this.maxWidth});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    
    double horizontalPadding;
    if (screenWidth > 1200) {
      horizontalPadding = 120;
    } else if (screenWidth > 900) {
      horizontalPadding = 80;
    } else if (screenWidth > 600) {
      horizontalPadding = 40;
    } else {
      horizontalPadding = 20;
    }

    return ConditionalPaddingColumn(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      excludePaddingIndices: const [5],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'What makes us unique?',
            style: appTextTheme.titleLarge
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            "We don't just design a new space for you, we help you maintain it!",
            style: appTextTheme.titleLarge?.copyWith(color: const Color(0XFFFF9800))
          ),
        ),
        verticalSpaceMedium,
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'Discounted AMC packages to maintain your new home',
            style: appTextTheme.titleLarge?.copyWith(color: AppColors.secondary)
          ),
        ),
        verticalSpaceMedium,
        SizedBox(
          height: 230,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? horizontalPadding : 0,
                  right: 16
                ),
                child: Container(
                  width: isMobile ? screenWidth * 0.8 : 226,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: const Color(0xfff2f2f2)
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: isMobile ? screenWidth * 0.8 : 266,
                        height: 159,
                        decoration: BoxDecoration(
                          image: const DecorationImage(
                            image: AssetImage(AppPaths.carPersonIcon),
                            fit: BoxFit.cover
                          ),
                          borderRadius: BorderRadius.circular(5),
                          color: const Color(0xff9a31b7)
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0xff61007D),
                                    Color(0xffB000E3)
                                  ]
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                "flat 30% off",
                                style: appTextTheme.titleSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      verticalSpaceSmall,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Pest Control',
                          style: appTextTheme.labelMedium?.copyWith(
                            color: AppColors.primary
                          ),
                        ),
                      ),
                      verticalSpaceSmall,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Starting at ₹1,200 for 1 yr',
                          style: appTextTheme.titleSmall?.copyWith(
                            color: AppColors.secondary
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        verticalSpaceLargest,
        BmtAssuranceSectionWeb(),
      ],
    );
  }

}




