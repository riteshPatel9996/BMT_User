import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class EnterpriseSolutionCard extends ConsumerWidget {
  const EnterpriseSolutionCard({super.key});

  final List<String> enterpriseFeatures = const [
    '50% Off on your first booking (u5p to ₹ 1000)',
    'Get a 10% off voucher for your employees',
    'Dedicated Relationship Manager',
    'GST tax invoice',
    'BMT 30 day assurance',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 0),
      child: isMobile || isTablet ? _buildMobileLayout() : _buildDesktopLayout(context),
    );
  }

  Widget _buildMobileLayout() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.black87, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            child: Image.asset(
              width: double.infinity,
              AppPaths.officeChair,
              fit: BoxFit.cover,
              height: 173,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                    alignment: Alignment.centerLeft,
                    child: SvgPicture.asset(SvgPaths.bookMyTaskEnterprise)),
                Text('enterprise solutions',
                    style: appTextTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.orangeColor,
                        fontSize: kIsWeb ? 32 : 32.sp)),
                verticalSpaceRegular,
                Text(
                    'Your Growth Partner! We offer on-demand services to handle your non-core tasks, allowing you to focus on what matters most.',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.grey.shade700)),
                verticalSpaceRegular,
                ListView.separated(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: enterpriseFeatures.length,
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: EnterPriseTile(enterpriseFeatures[index], true),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return const Divider(
                      color: AppColors.orangeColor,
                      thickness: 1,
                    );
                  },
                ),
                verticalSpaceRegular,
                ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                            horizontal: 4.w, vertical: 14.h),
                        backgroundColor: AppColors.orangeColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8))),
                    onPressed: () {},
                    child: Text(
                      'Start your growth journey now!',
                      style: appTextTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500),
                    ))
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 600,
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                AppPaths.officeChair,
                height: double.infinity,
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: MediaQuery.of(context).size.width*.42,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 65),
              decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(SvgPaths.bookMyTaskEnterprise),
                  Text('enterprise solutions',
                      style: appTextTheme.labelLarge?.copyWith(
                          fontSize: kIsWeb ? 48 : 48.sp, color: AppColors.orangeColor)),
                  verticalSpaceSemiLarge,
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: enterpriseFeatures.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          child:
                              EnterPriseTile(enterpriseFeatures[index], false),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const Divider(
                          color: AppColors.orangeColor,
                          thickness: 1,
                        );
                      },
                    ),
                  ),
                  verticalSpaceSemiLarge,
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 24.h),
                          backgroundColor: AppColors.orangeColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8))),
                      onPressed: () {},
                      child: Text(
                        'Start your growth journey now!',
                        style: appTextTheme.labelMedium
                            ?.copyWith(
                            color: Colors.white,
                            fontSize: kIsWeb ? 18 : 18.sp),
                      ))
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Row EnterPriseTile(String text, bool isMobile) => Row(children: [
        SvgPicture.asset(SvgPaths.tickOrangeIcon),
        horizontalSpaceTiny,
        Expanded(
          child: Text(text,
              style: appTextTheme.displayMedium?.copyWith(
                  color: Colors.white, fontSize: isMobile ? 18 : 23)),
        )
      ]);
}
