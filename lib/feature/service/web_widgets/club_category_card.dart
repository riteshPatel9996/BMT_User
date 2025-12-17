import 'dart:ui';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClubCardCategory extends ConsumerWidget {
  const ClubCardCategory({super.key});

  @override
  Widget build(BuildContext context,WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Container(
      padding:  EdgeInsets.symmetric(horizontal:isMobile ||isTablet ? 16: 29,vertical:isMobile ||isTablet ? 16: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: isMobile ||isTablet ? clubCardMobileView(context):clubCardWebView(context),
    );}

  clubCardMobileView(BuildContext context){
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(
          SvgPaths.bookMyTaskClubIcon,
          width: 182,
        ),
        verticalSpaceTiny,
        InkWell(
          onTap: (){
            context.router.push(const BmtClubRoute());
          },
          child: Text(
            "Join now ",
            style: appTextTheme.headlineSmall?.copyWith(
                fontSize: kIsWeb ? 14 : 14.sp,
                decoration: TextDecoration.underline, color: Colors.white),
          ),
        ),
        verticalSpaceSmall,
        const Divider(
          color: Colors.white,
        ),
        verticalSpaceSmall,
        ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal, // ← THIS IS LIKELY THE PROBLEM
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(8, (index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 4.0),
                  child: Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(8),
                      image: const DecorationImage(
                        image: AssetImage(AppPaths.livingHome), // dynamic image list
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        )

      ],
    );
  }

  clubCardWebView(BuildContext context) {
    return  Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgPicture.asset(
              SvgPaths.bookMyTaskClubIcon,
              width: 182,
            ),
            verticalSpaceTiny,
            InkWell(
              onTap: (){
                context.router.push(const BmtClubRoute());
              },              child: Text(
                "Join now ",
                style: appTextTheme.headlineSmall?.copyWith(
                    fontSize: kIsWeb ? 14 : 14.sp,
                    decoration: TextDecoration.underline, color: Colors.white),
              ),
            ),
          ],
        ),
        horizontalSpaceLessThenRegular,
        Flexible(
          child:  ScrollConfiguration(
            behavior: const ScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
              },
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: List.generate(8, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 4.0),
                    child: Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white),
                        borderRadius: BorderRadius.circular(8),
                        image: const DecorationImage(
                          image: AssetImage(AppPaths.livingHome), // dynamic image list
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        )

      ],
    );
  }

}
