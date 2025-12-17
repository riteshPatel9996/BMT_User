import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/gradient_text_widget.dart';
import 'package:bookmytask/feature/bmt_club/provider/plan_metadata_provider.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:bookmytask/feature/bmt_club/provider/loading_provider.dart';
import 'package:bookmytask/feature/bmt_club/service/bmt_club_service.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BenefitsGrid extends StatelessWidget {
  BenefitsGrid({
    super.key,
  });
  final benefits = [
    {
      'title': 'Flat 25% off on First Booking',
      'description':
          'Get 25% off on any service (up to ₹500) for your first booking as a BMT Club member',
      'icon': SvgPaths.gradientPercent,
    },
    {
      'title': '10% Cashback on Every Booking',
      'description':
          """"'For all future bookings, enjoy 10% cashback in your BMT Wallet (up to ₹100 per booking) after your first booking! Because who doesn\'t love a little something back?""",
      'icon': SvgPaths.gradientRupee,
    },
    {
      'title': 'Happy Hours Access',
      'description':
          'Get ready for crazy discounts during exclusive BMT Happy Hours! Snag select services with up to 80% off!',
      'icon': SvgPaths.gradientTimer,
    },
    {
      'title': 'Free Spare Part Runs',
      'description':
          'Need a spare part? No worries! BMT Club members enjoy 30 minutes of free spare procurement. Just tell us what you need!',
      'icon': SvgPaths.gradientMultipleStop,
    },
    {
      'title': 'Task Insurance',
      'description':
          'Worry-free tasks! All bookings come with insurance for accidental damages up to ₹10,000. (Online bookings only) Peace of mind included!',
      'icon': SvgPaths.gradientLocalPolice,
    },
    {
      'title': '2X Referrals',
      'description':
          'Refer a friend and get 2X benefits! Earn ₹200 in your BMT Wallet for each successful referral.',
      'icon': SvgPaths.gradientGroupRupee,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return isMobile || isTablet
        ? _buildMobileTabletView(benefits, isMobile, isTablet)
        : _buildWebView(context, benefits, isMobile, isTablet);
  }

  Widget _buildWebView(BuildContext context, List<Map<String, String>> benefits,
      bool isMobile, bool isTablet) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 121.0),
      child: Column(
        children: List.generate(
          (benefits.length / (isMobile ? 1 : 2)).ceil(),
          (index) {
            final first = benefits[index * (isMobile ? 1 : 2)];
            final secondIndex = index * 2 + 1;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: benifitWidget(first, isMobile, isTablet)),
                  if (!isMobile && secondIndex < benefits.length)
                    horizontalSpaceRegular,
                  if (!isMobile && secondIndex < benefits.length)
                    Expanded(
                        child: benifitWidget(
                            benefits[secondIndex], isMobile, isTablet)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMobileTabletView(
      List<Map<String, String>> benefits, bool isMobile, bool isTablet) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: benefits.map((benefit) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: benifitWidget(benefit, isMobile, isTablet),
          );
        }).toList(),
      ),
    );
  }

  Widget benifitWidget(
      Map<String, String> benefit, bool isMobile, bool isTablet) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFEA75)),
        color: const Color(0xFF62027E),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.asset(
            benefit['icon']!,
            height: isMobile
                ? 40
                : isTablet
                    ? 60
                    : 80,
            width: isMobile
                ? 35
                : isTablet
                    ? 55
                    : 70,
            fit: BoxFit.fill,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GradientText(
                  text: benefit['title']!,
                  style: appTextTheme.titleMedium?.copyWith(
                        fontSize: isMobile
                            ? 16
                            : isTablet
                                ? 20
                                : 24,
                      ) ??
                      TextStyle(fontSize: kIsWeb ? 20 : 20.sp, height: 1.2),
                  gradientColors: const [
                    Color(0xffFFEA75),
                    Color(0xffFEE66C),
                    Color(0xffFDD84E),
                    Color(0xffF8AF3C),
                    Color(0xffBD7611),
                  ],
                  stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
                ),
                isMobile
                    ? verticalSpaceRegular
                    : isTablet
                        ? verticalSpaceMoreThanRegular
                        : verticalSpaceMedium,
                Text(
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  benefit['description']!,
                  style: appTextTheme.bodySmall?.copyWith(
                    fontSize: isMobile
                        ? 12
                        : isTablet
                            ? 14
                            : 16,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SignUpButtonWidget extends ConsumerWidget {
  const SignUpButtonWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final planMetaData = ref.watch(planMetadataProvider);
    final userDetails = ref.watch(userDetailsProvider);

    return planMetaData.when(
      data: (plans) {
        if (plans.isEmpty) {
          return const Center(
            child: Text(
              'No active plans available',
              style: TextStyle(color: Colors.white),
            ),
          );
        }

        final plan = plans.first; // Get the first active plan

        // Check membership status
        return userDetails.when(
          data: (user) {
            final hasMembership = user?.membership != null;

            if (hasMembership) {
              return Column(
                children: [
                  InkWell(
                    onTap: () async {
                      // Purchase membership (allow re-purchase)
                      try {
                        await ref
                            .read(bmtClubServiceProvider)
                            .purchaseMembership(
                              planId: 2, // Use constant plan ID as requested
                              context: context,
                              ref: ref,
                            );
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('An unexpected error occurred: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(colors: [
                          Color(0xffFFEA75),
                          Color(0xffBD7611),
                        ]),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20.0, horizontal: 65),
                        child: Column(
                          children: [
                            Text(
                              'Congratulations!',
                              style: appTextTheme.titleLarge?.copyWith(
                                fontSize: isMobile
                                    ? 18
                                    : isTablet
                                        ? 24
                                        : 32,
                                color: AppColors.primary,
                              ),
                            ),
                            isMobile
                                ? verticalSpaceSmall
                                : verticalSpaceRegular,
                            Text(
                              "You’re a BMT Club Member",
                              style: appTextTheme.displayMedium?.copyWith(
                                fontSize: isMobile
                                    ? 16
                                    : isTablet
                                        ? 20
                                        : 24,
                                color: AppColors.primary,
                              ),
                            ),
                            isMobile
                                ? verticalSpaceSmall
                                : verticalSpaceRegular,
                            InkWell(
                              onTap: (){

                              },
                              child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      color: AppColors.primary),
                                  child: GradientText(
                                    text: "Explore happy hour deals",
                                    style: appTextTheme.bodyMedium!.copyWith(
                                      fontSize: isMobile
                                          ? 14
                                          : isTablet
                                              ? 18
                                              : 20,
                                      decorationColor: const Color(0xFFF8AF3C),
                                    ),
                                    gradientColors: const [
                                      Color(0xFFFFEA75),
                                      Color(0xFFFEE66C),
                                      Color(0xFFFDD84E),
                                      Color(0xFFF8AF3C),
                                      Color(0xFFBD7611),
                                    ],
                                  )),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  FittedBox(
                    child: Text(
                      plan.promotionalTitle ?? " 🎉  Flat 80% off  🎉 ",
                      style: appTextTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontSize: isMobile
                            ? 16
                            : isTablet
                                ? 24
                                : 32,
                      ),
                    ),
                  ),
                  isMobile ? verticalSpaceSmall : verticalSpaceMedium,
                  FittedBox(
                    child: Text(
                      plan.promotionalDescription ??
                          "Limited-time Introductory Offer—Don't miss out!",
                      style: appTextTheme.displayMedium?.copyWith(
                        fontSize: isMobile
                            ? 14
                            : isTablet
                                ? 24
                                : 32,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  isMobile ? verticalSpaceSmall : verticalSpaceMediumLarge,
                  InkWell(
                    onTap: () async {
                      // Purchase membership
                      try {
                        await ref
                            .read(bmtClubServiceProvider)
                            .purchaseMembership(
                              planId: 2, // Use constant plan ID as requested
                              context: context,
                              ref: ref,
                            );
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('An unexpected error occurred: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(colors: [
                          Color(0xffFFEA75),
                          Color(0xffBD7611),
                        ]),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 20.0, horizontal: 65),
                        child: Column(
                          children: [
                            Text.rich(
                              TextSpan(
                                style: appTextTheme.titleLarge?.copyWith(
                                  fontSize: isMobile
                                      ? 18
                                      : isTablet
                                          ? 24
                                          : 32,
                                ),
                                children: [
                                  const TextSpan(text: 'Sign up for just '),
                                  TextSpan(
                                    text:
                                        '₹${plan.nonOfferPrice?.toStringAsFixed(0) ?? "999"} ',
                                    style: const TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                      color: Color(0XFFFFEA75),
                                    ),
                                  ),
                                  TextSpan(
                                    text:
                                        '₹${plan.offerPrice?.toStringAsFixed(0) ?? "49"} for ${plan.durationMonths ?? 3} Months! ',
                                  ),
                                ],
                              ),
                            ),
                            isMobile
                                ? verticalSpaceSmall
                                : verticalSpaceRegular,
                            Text(
                              plan.buttonText ?? "Save over ₹12,000 a year! ",
                              style: appTextTheme.displayMedium?.copyWith(
                                fontSize: isMobile
                                    ? 16
                                    : isTablet
                                        ? 20
                                        : 24,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
          },
          loading: () => const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          ),
          error: (error, stack) => const Center(
            child: Text(
              'Failed to load user details',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: Colors.white,
        ),
      ),
      error: (error, stack) => const Center(
        child: Text(
          'Failed to load plan details',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class BuildServiceCard extends StatefulWidget {
  const BuildServiceCard({
    super.key,
  });

  @override
  State<BuildServiceCard> createState() => _BuildServiceCardState();
}

class _BuildServiceCardState extends State<BuildServiceCard> {
  final ScrollController _scrollController = ScrollController();

  Widget _buildServiceCard(String title, String discount, bool isMobile) {
    return Column(
      children: [
        Container(
          width: isMobile ? 144 : 226,
          height: isMobile ? 144 : 226,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: const Color(0xff9a31b7)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 16, vertical: isMobile ? 4 : 9),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xffFFEA75), Color(0xffBD7611)]),
                  borderRadius: BorderRadius.circular(isMobile ? 5 : 8),
                ),
                child: Text(
                  discount,
                  style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.primary, fontSize: isMobile ? 14 : 16),
                ),
              ),
            ],
          ),
        ),
        verticalSpaceSmall,
        Center(
          child: Text('IKEA Assembly',
              style: appTextTheme.headlineSmall?.copyWith(
                  fontSize: isMobile ? 14 : 16, color: Colors.white)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenSize = MediaQuery.of(context).size;

    return SizedBox(
      height: isMobile ? 180 : 260,
      child: ScrollConfiguration(
        behavior: const ScrollBehavior().copyWith(
          scrollbars: false, // Set to true if you want visible scrollbars
          dragDevices: {
            PointerDeviceKind.touch,
            PointerDeviceKind.mouse,
            PointerDeviceKind.trackpad,
          },
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 20,
          itemBuilder: (context, index) {
            return _buildServiceCard(
                'IKEA Assembly $index', 'Flat 30% off', isMobile);
          },
        ),
      ),
    );
  }
}
