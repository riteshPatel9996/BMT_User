import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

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
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;

    // Calculate number of columns based on screen width
    int crossAxisCount;
    double horizontalPadding;

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal:
              isMobileDevice ? 16 : MediaQuery.of(context).size.width * 0.1),
      child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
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
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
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
                        fontSize: 32)),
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

  Widget _buildDesktopLayout() {
    return Container(
      height: 600.h,
      decoration: BoxDecoration(
          color: Colors.black87, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(SvgPaths.bookMyTaskEnterprise),
                  Text('enterprise solutions',
                      style: appTextTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.orangeColor)),
                  Expanded(
                    child: ListView.separated(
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
                        style: appTextTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w500),
                      ))
                ],
              ),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
              child: Image.asset(
                AppPaths.officeChair,
                fit: BoxFit.cover,
                height: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Row EnterPriseTile(String text, bool isMobile) => Row(children: [
        SvgPicture.asset(SvgPaths.tickOrangeIcon),
        Expanded(
          child: Text(text,
              style: appTextTheme.displayMedium?.copyWith(
                  color: Colors.white, fontSize: isMobile ? 18 : 24)),
        )
      ]);
}
