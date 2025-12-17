import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/common_faq_widget.dart';
import '../../../core/widgets/gradient_text_widget.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../../core/widgets/loader.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../../profile/provider/fetch_profile_faq_provider.dart';
import '../web_widgets/bmt_club_body_web.dart';
import '../widgets/benefits_list.dart';
import '../widgets/club_header.dart';
import '../provider/plan_metadata_provider.dart';
import '../provider/user_details_provider.dart';
import '../provider/loading_provider.dart';
import '../service/bmt_club_service.dart';

@RoutePage()
class BmtClubPage extends ConsumerStatefulWidget {
  const BmtClubPage({super.key});

  @override
  ConsumerState<BmtClubPage> createState() => _BmtClubPageState();
}

class _BmtClubPageState extends ConsumerState<BmtClubPage> {
  DateTime? _startTime;
  Timer? _timer;
  bool _showLoader = true;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final planMetaData = ref.watch(planMetadataProvider);
    final userDetails = ref.watch(userDetailsProvider);
    final isLoading = planMetaData.isLoading || userDetails.isLoading;

    // Start timer when loading begins
    if (isLoading && _startTime == null) {
      _startTime = DateTime.now();
      _showLoader = true;
    }

    // When loading completes, ensure minimum 2 seconds
    if (!isLoading && _startTime != null && _showLoader) {
      final elapsed = DateTime.now().difference(_startTime!);
      final remaining = const Duration(seconds: 2) - elapsed;

      if (remaining > Duration.zero) {
        _timer?.cancel();
        _timer = Timer(remaining, () {
          if (mounted) {
            setState(() {
              _showLoader = false;
              _startTime = null;
            });
          }
        });
      } else {
        _timer?.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _showLoader = false;
              _startTime = null;
            });
          }
        });
      }
    }

    // Show loader if still loading or minimum time hasn't passed
    if (isLoading || _showLoader) {
      return const Scaffold(
        body: CommonScreenNavLoader(),
      );
    }

    return kIsWeb
        ? Scaffold(
            body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [
              Color(0xff62027e),
              Color(0xffaf01e4),
            ])),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const TopNavBarWeb(),
                            const BmtClubBodyWeb(
                              maxWidth: double.maxFinite,
                            ),
                            verticalSpaceLarge100,
                            const WebFooterSection(),
                          ],
                        ),
                      ),
                    ),
                    if (!userDetails.when(
                      data: (user) => user?.membership != null,
                      loading: () => false,
                      error: (_, __) => false,
                    ))
                      InkWell(
                        onTap: () async {
                          // Purchase membership
                          try {
                            await ref
                                .read(bmtClubServiceProvider)
                                .purchaseMembership(
                                  planId:
                                      2, // Use constant plan ID as requested
                                  context: context,
                                  ref: ref,
                                );
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content:
                                      Text('An unexpected error occurred: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: const LinearGradient(colors: [
                                Color(0xffFFEA75),
                                Color(0xffBD7611),
                              ])),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "Join The Club!",
                                  style: appTextTheme.titleLarge
                                      ?.copyWith(color: AppColors.primary),
                                ),
                                Text(
                                  " @Just ₹49 ",
                                  style: appTextTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ))
        : Scaffold(
            backgroundColor: AppColors.primary,
            body: Container(
              width: double.maxFinite,
              height: double.maxFinite,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  stops: [0.5, 1],
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xff62027e),
                    Color(0xffaf01e4),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child:  Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            verticalSpaceRegular,
                            SymmetricPadding(
                              child: Row(
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.pop(context);
                                    },
                                    child: const Icon(
                                      Icons.arrow_back_ios,
                                      color: Color(0xffD9D9D9),
                                    ),
                                  ),
                                  horizontalSpaceTiny,
                                  SvgPicture.asset(
                                    SvgPaths.bookMyTaskClubGroupIcon,
                                    height: 38,
                                    width: 151,
                                  )
                                ],
                              ),
                            ),
                            verticalSpaceRegular,
                            Center(child: Image.asset(AppPaths.maskGroup)),
                            verticalSpaceRegular,
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 32),
                              child: ClubHeader(),
                            ),
                            verticalSpaceRegular,
                            const SymmetricPadding(child: BenefitsList()),
                            verticalSpaceLarge,
                            SizedBox(
                              height: 180,
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  _buildServiceCard(
                                      'IKEA Assembly', 'Flat 30% off'),
                                  _buildServiceCard(
                                      'IKEA Assembly', 'Flat 30% off'),
                                  _buildServiceCard(
                                      'IKEA Assembly', 'Flat 30% off'),
                                ],
                              ),
                            ),
                            verticalSpaceLargest,
                            Center(
                              child: Text(
                                "Impressed already?",
                                style: appTextTheme.displayMedium
                                    ?.copyWith(color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            verticalSpaceSmall,
                            Center(
                              child: Text(
                                "But wait! There's more!",
                                style: appTextTheme.displayMedium
                                    ?.copyWith(color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            verticalSpaceLargest,
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Column(
                                children: [
                                  // Row 1
                                  IntrinsicHeight(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Personal RM',
                                            description:
                                                'A dedicated manager to support you with bookings and task updates. Feel the VIP love!',
                                            iconPath:
                                                SvgPaths.gradientConcierge,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Special Offers',
                                            description:
                                                'Get exclusive deals and promotions designed just for our awesome BMT Club members.',
                                            iconPath: SvgPaths.gradientShopping,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: 12),

                                  // Row 2
                                  IntrinsicHeight(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Priority Service',
                                            description:
                                                'Skip the wait! Enjoy priority access during high-demand times and for newly launched services.',
                                            iconPath: SvgPaths.gradientBookmark,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Exclusive Services',
                                            description:
                                                'Experience a little extra convenience with member only services. Because you deserve the best!',
                                            iconPath: SvgPaths.gradientHome,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  SizedBox(height: 12),

                                  // Row 3
                                  IntrinsicHeight(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Superstar Club',
                                            description:
                                                'Our most exclusive invite-only club: unmatched rewards, cashbacks, and benefits!',
                                            iconPath: SvgPaths.gradientStars,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Expanded(
                                          child: AdditionalBenefit(
                                            title: 'Exclusive Coupons',
                                            description:
                                                'Unlock discount codes and special coupons, just for BMT Club members! Why pay full price?',
                                            iconPath: SvgPaths.gradientToken,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceLargest,
                            // Testimonial Section
                            SizedBox(
                              height: 231,
                              child: PageView.builder(
                                itemCount: 7,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(
                                            5,
                                            (index) => Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 2),
                                              child: SvgPicture.asset(
                                                SvgPaths.gradientStar,
                                              ),
                                            ),
                                          ),
                                        ),
                                        verticalSpaceRegular,
                                        Text(
                                          "Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con read more",
                                          style: appTextTheme.headlineSmall
                                              ?.copyWith(
                                            color: Colors.white,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        verticalSpaceRegular,
                                        Text(
                                          'Divya K',
                                          style: appTextTheme.labelMedium
                                              ?.copyWith(
                                            foreground: Paint()
                                              ..shader = const LinearGradient(
                                                colors: [
                                                  Color(0xffFFEA75),
                                                  Color(0xffFEE66C),
                                                  Color(0xffFDD84E),
                                                  Color(0xffF8AF3C),
                                                  Color(0xffBD7611),
                                                ],
                                                stops: [
                                                  0.0,
                                                  0.25,
                                                  0.5,
                                                  0.75,
                                                  1.0
                                                ],
                                              ).createShader(
                                                const Rect.fromLTWH(
                                                    0.0, 0.0, 250.0, 70.0),
                                              ),
                                          ),
                                        ),
                                        verticalSpaceSmall,
                                        Text(
                                          'BMT Club member',
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            fontSize: kIsWeb ? 12 : 12.sp,
                                            foreground: Paint()
                                              ..shader = const LinearGradient(
                                                colors: [
                                                  Color(0xffFFEA75),
                                                  Color(0xffFEE66C),
                                                  Color(0xffFDD84E),
                                                  Color(0xffF8AF3C),
                                                  Color(0xffBD7611),
                                                ],
                                                stops: [
                                                  0.0,
                                                  0.25,
                                                  0.5,
                                                  0.75,
                                                  1.0
                                                ],
                                              ).createShader(
                                                const Rect.fromLTWH(
                                                    0.0, 0.0, 250.0, 70.0),
                                              ),
                                          ),
                                        ),
                                        verticalSpaceRegular,
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: List.generate(
                                            7,
                                            (i) => Container(
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 3),
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.transparent,
                                                border: Border.all(
                                                    width: 2,
                                                    color:
                                                        Colors.purple.shade800),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.all(2),
                                                child: Container(
                                                  width: 10,
                                                  height: 10,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: i == index
                                                        ? Colors.purple.shade800
                                                        : Colors.transparent,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const CardWidgetMobile(),
                            verticalSpaceLarge100
                          ],
                        ),
                      ),
                    ),
                    Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            vertical: 24.0, horizontal: 16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [
                            Color(0xffFFEA75),
                            Color(0xffBD7611),
                          ]),
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(30),
                              topRight: Radius.circular(30)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 8.0,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: planMetaData.when(
                          data: (plans) {
                            if (plans.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No active plans available',
                                  style: TextStyle(color: AppColors.primary),
                                ),
                              );
                            }

                            final plan =
                                plans.first; // Get the first active plan

                            // Check membership status
                            return userDetails.when(
                              data: (user) {
                                final hasMembership = user?.membership != null;

                                if (hasMembership) {
                                  return Column(
                                    children: [
                                      Text(
                                        'Congratulations!',
                                        style: appTextTheme.titleMedium
                                            ?.copyWith(
                                                color: AppColors.primary),
                                      ),
                                      verticalSpaceSmall,
                                      Text(
                                        "You're a BMT Club Member",
                                        style: appTextTheme.bodySmall?.copyWith(
                                            color: AppColors.primary),
                                      ),
                                      verticalSpaceSmall,
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                            onPressed: () {
                                              context.router.push(
                                                  TaskCategoriesRoute(
                                                      categoryId: 0,
                                                      isComeFromDiscountedServices:
                                                          false,
                                                      isComeFromHappyHourServices:
                                                          true));
                                            },
                                            child: GradientText(
                                              text: "Explore happy hour deals",
                                              style: appTextTheme.bodyMedium!
                                                  .copyWith(
                                                decorationColor:
                                                    const Color(0xFFF8AF3C),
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
                                  );
                                } else {
                                  return Column(
                                    children: [
                                      Text(
                                        plan.promotionalTitle ??
                                            " 🎉  Flat 80% off  🎉 ",
                                        style: appTextTheme.bodyMedium
                                            ?.copyWith(
                                                color: AppColors.primary),
                                      ),
                                      verticalSpaceSmall,
                                      Text(
                                        plan.promotionalDescription ??
                                            "Limited-time Introductory Offer—Don't miss out!",
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                                color: AppColors.primary),
                                      ),
                                      verticalSpaceSmall,
                                      ValueListenableBuilder<bool>(
                                        valueListenable:
                                            membershipLoadingNotifier,
                                        builder: (context, isLoading, child) {
                                          return ElevatedButton(
                                            onPressed: isLoading
                                                ? null
                                                : () async {
                                                    // Purchase membership
                                                    try {
                                                      await ref
                                                          .read(
                                                              bmtClubServiceProvider)
                                                          .purchaseMembership(
                                                            planId:
                                                                2, // Use constant plan ID as requested
                                                            context: context,
                                                            ref: ref,
                                                          );
                                                    } catch (e) {
                                                      if (context.mounted) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                                'An unexpected error occurred: $e'),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                      }
                                                    }
                                                  },
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 31),
                                              child: isLoading
                                                  ? Column(
                                                      children: [
                                                        const SizedBox(
                                                          width: 20,
                                                          height: 20,
                                                          child:
                                                              CircularProgressIndicator(
                                                            strokeWidth: 2,
                                                            valueColor:
                                                                AlwaysStoppedAnimation<
                                                                        Color>(
                                                                    Colors
                                                                        .white),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            height: 8),
                                                        Text(
                                                          'Processing...',
                                                          style: appTextTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ],
                                                    )
                                                  : Column(
                                                      children: [
                                                        FittedBox(
                                                          child: RichText(
                                                            maxLines: 1,
                                                            text: TextSpan(
                                                              style: appTextTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                foreground:
                                                                    Paint()
                                                                      ..shader =
                                                                          const LinearGradient(
                                                                        colors: [
                                                                          Color(
                                                                              0xffFFEA75),
                                                                          Color(
                                                                              0xffFEE66C),
                                                                          Color(
                                                                              0xffFDD84E),
                                                                          Color(
                                                                              0xffF8AF3C),
                                                                          Color(
                                                                              0xffBD7611),
                                                                        ],
                                                                        stops: [
                                                                          0.0,
                                                                          0.25,
                                                                          0.5,
                                                                          0.75,
                                                                          1.0
                                                                        ],
                                                                      ).createShader(
                                                                        const Rect
                                                                            .fromLTWH(
                                                                            0.0,
                                                                            0.0,
                                                                            200.0,
                                                                            70.0),
                                                                      ),
                                                              ),
                                                              children: [
                                                                const TextSpan(
                                                                    text:
                                                                        "Sign up for just "),
                                                                TextSpan(
                                                                  text:
                                                                      "₹${plan.nonOfferPrice?.toStringAsFixed(0) ?? "999"}",
                                                                  style:
                                                                      const TextStyle(
                                                                    decoration:
                                                                        TextDecoration
                                                                            .lineThrough,
                                                                    color: Color(
                                                                        0XFFFFEA75),
                                                                  ),
                                                                ),
                                                                TextSpan(
                                                                  text:
                                                                      " ₹${plan.offerPrice?.toStringAsFixed(0) ?? "49"} for ${plan.durationMonths ?? 3} Months! ",
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        Text(
                                                          plan.buttonText ??
                                                              "Save over ₹12,000 a year! ",
                                                          style: appTextTheme
                                                              .bodySmall
                                                              ?.copyWith(
                                                            foreground: Paint()
                                                              ..shader =
                                                                  const LinearGradient(
                                                                colors: [
                                                                  Color(
                                                                      0xffFFEA75),
                                                                  Color(
                                                                      0xffFEE66C),
                                                                  Color(
                                                                      0xffFDD84E),
                                                                  Color(
                                                                      0xffF8AF3C),
                                                                  Color(
                                                                      0xffBD7611),
                                                                ],
                                                                stops: [
                                                                  0.0,
                                                                  0.25,
                                                                  0.5,
                                                                  0.75,
                                                                  1.0
                                                                ],
                                                              ).createShader(
                                                                const Rect
                                                                    .fromLTWH(
                                                                    0.0,
                                                                    0.0,
                                                                    200.0,
                                                                    70.0),
                                                              ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  );
                                }
                              },
                              loading: () => const SizedBox.shrink(), // This should not happen as we check loading state earlier
                              error: (error, stack) => const Center(
                                child: Text(
                                  'Failed to load user details',
                                  style: TextStyle(color: AppColors.primary),
                                ),
                              ),
                            );
                          },
                          loading: () => const SizedBox.shrink(), // This should not happen as we check loading state earlier
                          error: (error, stack) => const Center(
                            child: Text(
                              'Failed to load plan details',
                              style: TextStyle(color: AppColors.primary),
                            ),
                          ),
                        )),
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildServiceCard(String title, String discount) {
    return Column(
      children: [
        Container(
          width: 144,
          height: 144,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: const Color(0xff9a31b7)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [Color(0xffFFEA75), Color(0xffBD7611)]),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  discount,
                  style: appTextTheme.titleSmall
                      ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 14 : 14.sp),
                ),
              ),
            ],
          ),
        ),
        verticalSpaceSmall,
        Center(
          child: Text('IKEA Assembly',
              style: appTextTheme.headlineSmall?.copyWith(color: Colors.white)),
        ),
      ],
    );
  }
}

class ClubCardBodyMobile extends StatelessWidget {
  const ClubCardBodyMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class FrequentlyWidget extends ConsumerStatefulWidget {
  const FrequentlyWidget({super.key});

  @override
  ConsumerState<FrequentlyWidget> createState() => _FAQWidgetState();
}

class _FAQWidgetState extends ConsumerState<FrequentlyWidget> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    final faqClub = ref.watch(fetchProfileFAQWithSearchProvider((
    key: 'club membership',
    searchQuery: '',
    )));
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          faqClub.when(
              data: (faqList) {
                if (faqList.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Frequently Asked Questions",
                      style: appTextTheme.titleMedium?.copyWith(color: Colors.white),
                    ),
                    verticalSpaceMedium,
                    ...faqList.asMap().entries.map((entry) {
                      final index = entry.key;
                      final faq = entry.value;

                      return Column(
                        children: [
                          ExpandableSection(
                            index: index,
                            expandedIndex: expandedIndex,
                            onToggle: (newIndex) {
                              setState(() {
                                expandedIndex = newIndex;
                              });
                            },
                            title: faq.question ?? "Question not available",
                            questionStyle: appTextTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      ),
                            expandedText:
                            faq.answer ?? "Answer not available",
                           answerStyle: appTextTheme.headlineSmall?.copyWith(
                             color: Colors.white,
                           ),
                          ),
                          if (index < faqList.length - 1)
                            const Divider(
                              color: Color(0xffCACACA),
                              thickness: 1,
                            ),
                        ],
                      );
                    }).toList(),
                  ],
                );
              },
              error: (er, st) => Text(er.toString()),
              loading: () => const CircularProgressIndicator()),
        ],
      ),
    );
  }

}

class CardWidgetMobile extends StatelessWidget {
  const CardWidgetMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              AppPaths.card,
            ),
            Positioned(
              bottom: 40,
              child: Column(
                children: [
                  Text(
                    'Got a coupon code?',
                    style: appTextTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  verticalSpaceSmall,
                  Text(
                    'Redeem now',
                    style: appTextTheme.headlineSmall?.copyWith(
                        fontSize: kIsWeb ? 18 : 18.sp,
                        foreground: Paint()
                          ..shader = const LinearGradient(
                            colors: [
                              Color(0xffFFEA75),
                              Color(0xffFEE66C),
                              Color(0xffFDD84E),
                              Color(0xffF8AF3C),
                              Color(0xffBD7611),
                            ],
                            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                          ).createShader(
                            const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                          ),
                        decoration: TextDecoration.underline,
                        decorationColor: const Color(0xffBD7611)),
                  ),
                ],
              ),
            ),
          ],
        ),
        verticalSpaceLargest,
        SymmetricPadding(
          child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      stops: [-4, 1],
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xffB000E3),
                        Color(0xff61007D),
                      ])),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: FrequentlyWidget(),
              )),
        ),
        verticalSpaceMedium,
        SymmetricPadding(
          child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      stops: [0.1, 1],
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xff62027e),
                        Color(0xffaf01e4),
                      ])),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Terms & Conditions",
                      style: appTextTheme.titleMedium
                          ?.copyWith(color: Colors.white),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                    ),
                  ],
                ),
              )),
        ),
      ],
    );
  }
}
