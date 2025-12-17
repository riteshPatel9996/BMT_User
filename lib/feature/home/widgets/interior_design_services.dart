import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';

class InteriorDesignServices extends ConsumerWidget {
  final double width;

  const InteriorDesignServices({
    super.key,
    required this.width,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final isMobileLayout = constraints.maxWidth < 800;
        final horizontalPadding =
            isMobileLayout ? 16.0 : 121.0;
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0XFFF2F2F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                isMobileLayout || isTablet
                    ? _buildMobileLayout(context, isMobile)
                    : _buildDesktopLayout(context, isMobile)
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isMobileDevice) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.only(topLeft:Radius.circular(8),topRight:Radius.circular(8)),
          child: Image.asset(
            AppPaths.livingHome,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16 ,vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(
                  16),
                decoration: BoxDecoration(
                  color: AppColors.orangeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'A task you just can\'t miss!',
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
             verticalSpaceMedium,
              Text('Interior Design Services',
                  style: appTextTheme.titleLarge
                      ?.copyWith(fontSize: kIsWeb ? 24 : 24.sp )),
              verticalSpaceRegular,
              Text(
                'Starting at just ₹1000 / sq. ft',
                style: appTextTheme.bodySmall
                    ?.copyWith(
                    color: Color(0xff6A6A6A), fontSize: kIsWeb ? 16 : 16.sp),
              ),
              verticalSpaceMedium,
              Text(
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus eget',
                  style: appTextTheme.headlineSmall
                      ?.copyWith(
                      color:AppColors.secondary,
                      fontSize: kIsWeb ? 14 : 14.sp)),
              verticalSpaceMedium,
              ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: 4,
                itemBuilder: (context, index) {
                  return _buildDesignerItem(
                      'Verified designers from our inhouse...', isMobileDevice);
                },
                separatorBuilder: (BuildContext context, int index) {
                  return const Divider(
                    height: 0,
                    color: AppColors.thirdColor,
                    thickness: 1,
                  );
                },
              ),
              verticalSpaceMedium,
              ElevatedButton(
                onPressed: () {
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Explore our offerings',
                  style: appTextTheme.bodyMedium
                      ?.copyWith(
                      fontSize: kIsWeb ? 18 : 18.sp,
                      fontWeight: FontWeight.w400),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget _buildDesktopLayout(BuildContext context, bool isMobileDevice) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: Padding(
  //           padding: const EdgeInsets.all(30),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Container(
  //                 padding: const EdgeInsets.symmetric(
  //                   horizontal: 16,
  //                   vertical: 10,
  //                 ),
  //                 decoration: BoxDecoration(
  //                   color: AppColors.orangeColor,
  //                   borderRadius: BorderRadius.circular(8),
  //                 ),
  //                 child: Text(
  //                   'A task you just can\'t miss!',
  //                   style: appTextTheme.bodyMedium?.copyWith(
  //                     fontWeight: FontWeight.w400,
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(height: 24),
  //               Text('Interior Design Services',
  //                   style: appTextTheme.titleLarge),
  //               const SizedBox(height: 8),
  //               Text(
  //                 'Starting at just ₹1000 / sq. ft',
  //                 style: appTextTheme.displayMedium,
  //               ),
  //               const SizedBox(height: 16),
  //               Text(
  //                   'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus eget',
  //                   style: appTextTheme.headlineSmall?.copyWith()),
  //               const SizedBox(height: 24),
  //               ListView.separated(
  //                 shrinkWrap: true,
  //                 itemCount: 4,
  //                 itemBuilder: (context, index) {
  //                   return _buildDesignerItem(
  //                       'Verified designers from our inhouse...',
  //                       isMobileDevice);
  //                 },
  //                 separatorBuilder: (BuildContext context, int index) {
  //                   return Divider(
  //                     color: AppColors.greyColor2,
  //                     thickness: 1,
  //                   );
  //                 },
  //               ),
  //               const SizedBox(height: 24),
  //               ElevatedButton(
  //                 onPressed: () {
  //                   context.router.push(const InteriorRoute());
  //                 },
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: Colors.purple[800],
  //                   padding: const EdgeInsets.symmetric(
  //                     horizontal: 10,
  //                     vertical: 16,
  //                   ),
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(8),
  //                   ),
  //                 ),
  //                 child: Text(
  //                   'Explore our offerings',
  //                   style: appTextTheme.bodyMedium
  //                       ?.copyWith(fontWeight: FontWeight.w400),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //       ClipRRect(
  //         borderRadius: const BorderRadius.only(
  //           topRight: Radius.circular(10),
  //           bottomRight: Radius.circular(10),
  //         ),
  //         child: Container(
  //           height: 600,
  //           width: MediaQuery.of(context).size.width * 0.5,
  //           child: Image.asset(
  //             AppPaths.livingHome,
  //             fit: BoxFit.cover,
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildDesignerItem(String text, bool isMobileDevice) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0XFFD9D9D9),
            ),
          ),
          horizontalSpaceSmall,
          Expanded(
            child: Text(text,
                style: appTextTheme.headlineSmall?.copyWith(
                    fontSize: isMobileDevice ?14 :16,
                    color: AppColors.secondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, bool isMobileDevice) {
    return Container(
      height: MediaQuery.of(context).size.height*.75,
      decoration: BoxDecoration(
          color: const Color(0xffF2F2F2), borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orangeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'A task you just can\'t miss!',
                      style: appTextTheme.labelMedium?.copyWith(
                        color: Colors.white
                      ),
                    ),
                  ),
                  verticalSpaceRegular,
                  Text('Interior Design Services',
                      style: appTextTheme.titleLarge),
                  verticalSpaceSmall,
                  Text(
                    'Starting at just ₹1000 / sq. ft',
                    style: appTextTheme.displayMedium?.copyWith(color: const Color(0xff6A6A6A)),
                  ),
                  verticalSpaceMoreThanRegular,
                  Text(
                      'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus eget',
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: Color(0xff6A6A6A)
                      )),
                  verticalSpaceMedium,
                  Expanded(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: 8,
                      itemBuilder: (context, index) {
                        return _buildDesignerItem(
                            'Verified designers from our inhouse...',
                            isMobileDevice);
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const Divider(
                          height: 0,
                          color: AppColors.greyColor2,
                          thickness: 1,
                        );
                      },
                    ),
                  ),
                  verticalSpaceMedium,
                  InkWell(
                    onTap: (){
                      // context.router.push(const InteriorRoute());
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.primary,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child:  Text(
                        'Explore our offerings',
                        style: appTextTheme.labelMedium
                            ?.copyWith(color: Colors.white),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width*0.5 ,
            child: ClipRRect(
              borderRadius: const BorderRadius.all(
                Radius.circular(12),
              ),
              child: Image.asset(
                AppPaths.livingHome,
                fit: BoxFit.cover,
                height: double.infinity,
              ),
            ),
          ),
        ],
      ),
    );
  }

}
