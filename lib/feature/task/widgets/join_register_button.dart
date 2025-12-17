import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class JoinRegisterButtons extends ConsumerWidget {
  const JoinRegisterButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const isWeb = kIsWeb;
    final userDetails = ref.watch(userDetailsProvider);

    return userDetails.when(
      data: (user) {
        // Check if user has membership
        final membershipName = user?.membership?.name;

        // Check if user is club member or enterprise member
        final isClubMember = membershipName == "Club Members" ||
            membershipName == "CLUB_MEMBERS";
        final isEnterpriseMember = membershipName == "Enterprise Solutions" ||
            membershipName == "ENTERPRISE";

        // Hide Join Now button if user is club member or enterprise member
        final shouldShowJoinNow = !isClubMember && !isEnterpriseMember;

        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (shouldShowJoinNow) ...[
            InkWell(
              onTap: () {
                context.router.push(const BmtClubRoute());
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    vertical: 16, horizontal: isWeb ? 58 : 28),
                decoration: BoxDecoration(
                  gradient: Gradients.secondaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("Join Now",
                    style: appTextTheme.titleSmall?.copyWith(
                        fontSize: kIsWeb ? 14 : 14.sp,
                        fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
              ),
            ),
            isWeb ? horizontalSpaceSmall : horizontalSpaceTiny,
          ],
          // InkWell(
          //   onTap: () {
          //     if (isWeb) {
          //       // For web, navigate to profile page with Your Information tab (index 2)
          //       context.router.push(ProfileRoute(initialTabIndex: 2));
          //     } else {
          //       // For mobile, navigate to edit profile page
          //       context.router.push(const EditProfileRoute());
          //     }
          //   },
          //   child: Container(
          //     padding:
          //         EdgeInsets.symmetric(vertical: 16, horizontal: isWeb ? 45 : 15),
          //     decoration: BoxDecoration(
          //       color: AppColors.orangeColor,
          //       borderRadius: BorderRadius.circular(8),
          //     ),
          //     child: Text("Register Now",
          //         style: appTextTheme.titleSmall?.copyWith(
          //             fontSize: 14.sp,
          //             color: Colors.white,
          //             fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
          //   ),
          // )
        ]);
      },
      loading: () => _buildShimmerButtons(isWeb),
      error: (error, stack) => _buildShimmerButtons(isWeb),
    );
  }

  Widget _buildShimmerButtons(bool isWeb) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      ShimmerBase(
        child: Container(
          padding:
              EdgeInsets.symmetric(vertical: 16, horizontal: isWeb ? 58 : 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text("Join Now",
              style: appTextTheme.titleSmall?.copyWith(
                  fontSize: kIsWeb ? 14 : 14.sp,
                  fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
        ),
      ),
      isWeb ? horizontalSpaceSmall : horizontalSpaceTiny,
      ShimmerBase(
        child: Container(
          padding:
              EdgeInsets.symmetric(vertical: 16, horizontal: isWeb ? 45 : 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text("Register Now",
              style: appTextTheme.titleSmall?.copyWith(
                  fontSize: kIsWeb ? 14 : 14.sp,
                  color: Colors.white,
                  fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
        ),
      )
    ]);
  }
}
