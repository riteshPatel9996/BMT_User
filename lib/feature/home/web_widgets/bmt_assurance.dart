import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

class BmTaskAssuranceService extends StatelessWidget {
  const BmTaskAssuranceService({super.key});

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding.horizontal(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text('BMT assurance', style: appTextTheme.titleMedium),
                horizontalSpaceMedium,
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
          SymmetricPadding.horizontal(
            child: Align(
              alignment: Alignment.bottomRight,
              child: Text('*Terms & Conditions apply',
                  style: appTextTheme.displaySmall?.copyWith(
                      color: const Color(0XFF000000), fontSize: 10.sp)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssuranceRow({
    required String icon,
    required String text1,
  }) {
    return Row(
      children: [
        SvgPicture.asset(
          icon,
          height: 20,
          width: 18,
        ),
        horizontalSpaceSmall,
        Expanded(
          child: Text(text1,
              style: appTextTheme.displaySmall
                  ?.copyWith(color: AppColors.secondary)),
        ),
      ],
    );
  }
}
