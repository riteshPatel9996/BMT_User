import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class BmTaskAssuranceCard extends StatelessWidget {
  const BmTaskAssuranceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('BMT assurance', style: appTextTheme.titleMedium),
        verticalSpaceRegular,
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.eventAvailableIcon,
                      text1: '30 days service warranty*',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.secureBookingProcessIcon,
                      text1: 'Secure booking process',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.taskInsuranceIcon,
                      text1: 'Task insurance*',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.currencyRupeeIcon,
                      text1: 'Transparent pricing',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.familyStarIcon,
                      text1: '100% task satisfaction',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.verifiedBySecurity,
                      text1: 'Verified by Securitas',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceTiny,
        Align(
          alignment: Alignment.bottomRight,
          child: Text('*Terms & Conditions apply',
              style: appTextTheme.displaySmall
                  ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 10 : 10.sp)),
        ),
      ],
    );
  }

  Widget _buildAssuranceRow({
    required String icon,
    required String text1,
    bool isRichText = false,
  }) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              isRichText
                  ? RichText(
                text: TextSpan(
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 12 : 12.sp),
                  children: [
                    const TextSpan(text: 'Verified by '),
                    TextSpan(
                      text: 'Securitas',
                      style: appTextTheme.titleSmall
                          ?.copyWith(
                        color: AppColors.secondary,
                        fontSize: kIsWeb ? 12 : 12.sp,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              )
                  : Text(
                text1,
                style: appTextTheme.titleSmall
                    ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 12 : 12.sp),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BmTaskAssuranceCardWeb extends StatelessWidget {
  const BmTaskAssuranceCardWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return isMobile || isTablet
        ? const BmTaskAssuranceCard()
        : webBmtAssuranceView();
  }

  Widget webBmtAssuranceView() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              horizontalSpaceMedium,
              Text(
                "BMT assurance",
                style: appTextTheme.bodyMedium?.copyWith(
                  fontSize: kIsWeb ? 18 : 18.sp,
                  color: AppColors.primary,
                ),
              ),
              horizontalSpaceMedium,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.eventAvailableIcon,
                      text1: '30 days service warranty*',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.familyStarIcon,
                      text1: '100% task satisfaction',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.currencyRupeeIcon,
                      text1: 'Transparent pricing',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAssuranceRow(
                      icon: SvgPaths.taskInsuranceIcon,
                      text1: 'Task insurance*',
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.verifiedBySecurity,
                      text1: 'Verified by Securitas',
                      isRichText: true,
                    ),
                    verticalSpaceSmall,
                    _buildAssuranceRow(
                      icon: SvgPaths.secureBookingProcessIcon,
                      text1: 'Secure booking process',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        verticalSpaceSmall,
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            "*Term and conditions apply",
            style: appTextTheme.bodySmall?.copyWith(
              color: AppColors.secondary,
              fontSize: kIsWeb ? 10 : 10.sp,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssuranceRow({
    required String icon,
    required String text1,
    bool isRichText = false,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(
          icon,
          height: 16,
          width: 16,
        ),
        horizontalSpaceTiny,
        Flexible(
          child: isRichText
              ? RichText(
                  text: TextSpan(
                    style: appTextTheme.displaySmall
                        ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary),
                    children: [
                      const TextSpan(text: 'Verified by '),
                      TextSpan(
                        text: 'Securitas',
                        style: appTextTheme.displaySmall
                            ?.copyWith(
                              fontSize: kIsWeb ? 14 : 14.sp, 
                              color: AppColors.secondary,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                    ],
                  ),
                )
              : Text(text1,
                  style: appTextTheme.displaySmall
                      ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary)),
        ),
      ],
    );
  }
}
