import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../web_widgets/benefits_grid.dart';
import '../web_widgets/coupon_code.dart';
import '../web_widgets/hero_section.dart';
import '../web_widgets/testimonial_section.dart';
import '../widgets/benefits_list.dart';
import '../widgets/club_header.dart';
import '../web_widgets/additional_benefits_grid.dart';

@RoutePage()
class BmtClubPage extends StatelessWidget {
  const BmtClubPage({super.key});

  @override
  Widget build(BuildContext context) {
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
                final maxWidth = constraints.maxWidth;
                return Column(
                  children: [
                    const TopNavBarWeb(),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            HeroSection(maxWidth: maxWidth),
                            verticalSpaceLarge,
                            BenefitsGrid(
                              maxWidth: maxWidth,
                            ),
                            verticalSpaceLarge100,
                            SignUpButtonWidget(
                              maxWidth: maxWidth,
                            ),
                            verticalSpaceLarge100,
                            const BuildServiceCard(),
                            verticalSpaceLarge100,
                            Center(
                              child: Text(
                                "Impressed already?",
                                style: appTextTheme.titleLarge?.copyWith(
                                    fontSize: 48, color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            verticalSpaceLarge,
                            AdditionalBenefitsGrid(
                              maxWidth: maxWidth,
                            ),
                            verticalSpaceLarge,
                            TestimonialSection(maxWidth: maxWidth),
                            verticalSpaceLarge,
                            const CouponCode(),
                            verticalSpaceLarge100,
                            WebFooterSection(width: constraints.maxWidth),
                            verticalSpaceLarge200,
                            verticalSpaceLarge200,
                            verticalSpaceLarge200,
                          ],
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
                child: Column(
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
                            const SymmetricPadding(child: ClubHeader()),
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
                            const SymmetricPadding(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  AdditionalBenefit(
                                    title: 'Personal RM',
                                    description:
                                        'A dedicated manager to support you with bookings and task updates. Feel the VIP love!',
                                    iconPath: SvgPaths.gradientConcierge,
                                  ),
                                  AdditionalBenefit(
                                    title: 'Special Offers',
                                    description:
                                        'Get exclusive deals and promotions designed just for our awesome BMT Club members.',
                                    iconPath: SvgPaths.gradientShopping,
                                  ),
                                  AdditionalBenefit(
                                    title: 'Priority Service',
                                    description:
                                        'Skip the wait! Enjoy priority access during high-demand times and for newly launched services.',
                                    iconPath: SvgPaths.gradientBookmark,
                                  ),
                                  AdditionalBenefit(
                                    title: 'Exclusive Services',
                                    description:
                                        'Experience a little extra convenience with member only services. Because you deserve the best!',
                                    iconPath: SvgPaths.gradientHome,
                                  ),
                                  AdditionalBenefit(
                                    title: 'Superstar Club',
                                    description:
                                        'Our most exclusive invite-only club: unmatched rewards, cashbacks, and benefits!',
                                    iconPath: SvgPaths.gradientStars,
                                  ),
                                  AdditionalBenefit(
                                    title: 'Exclusive Coupons',
                                    description:
                                        'Unlock discount codes and special coupons, just for BMT Club members! Why pay full price?',
                                    iconPath: SvgPaths.gradientToken,
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceLargest,
                            // Testimonial Section
                            SizedBox(
                              height: 200,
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
                                            fontSize: 12,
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
                                                    color: const Color(
                                                        0xff6A6A6A)),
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
                                                        ? Colors.white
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
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                Image.asset(AppPaths.card),
                                Positioned(
                                  bottom: 40,
                                  child: Column(
                                    children: [
                                      Text(
                                        'Got a coupon code?',
                                        style:
                                            appTextTheme.titleMedium?.copyWith(
                                          color: Colors.white,
                                        ),
                                      ),
                                      verticalSpaceSmall,
                                      Text(
                                        'Redeem now',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                                fontSize: 18,
                                                foreground: Paint()
                                                  ..shader =
                                                      const LinearGradient(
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
                                                        0.0, 0.0, 200.0, 70.0),
                                                  ),
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor:
                                                    const Color(0xffBD7611)),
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
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 24),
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
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 24),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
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
                        child: Column(
                          children: [
                            Text(
                              " 🎉  Flat 80% off  🎉 ",
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                            verticalSpaceSmall,
                            Text(
                              "Limited-time Introductory Offer—Don’t miss out!",
                              style: appTextTheme.headlineSmall
                                  ?.copyWith(color: AppColors.primary),
                            ),
                            verticalSpaceSmall,
                            ElevatedButton(
                                onPressed: () {},
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 31),
                                  child: Column(
                                    children: [
                                      Text(
                                        "Sign up for just ₹999 ₹49  for 3 Months! ",
                                        style:
                                            appTextTheme.bodyMedium?.copyWith(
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
                                                  0.0, 0.0, 200.0, 70.0),
                                            ),
                                        ),
                                      ),
                                      Text(
                                        "Save over ₹12,000 a year! ",
                                        style: appTextTheme.bodySmall?.copyWith(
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
                                                  0.0, 0.0, 200.0, 70.0),
                                            ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                          ],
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
                      ?.copyWith(color: AppColors.primary, fontSize: 14),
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

class FrequentlyWidget extends StatefulWidget {
  const FrequentlyWidget({super.key});

  @override
  State<FrequentlyWidget> createState() => _FAQWidgetState();
}

class _FAQWidgetState extends State<FrequentlyWidget> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            "Frequently Asked Questions",
            style: appTextTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          verticalSpaceMedium,
          _buildFAQItem(
            "Why should I subscribe to BMT Club Membership program?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            0,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Is there any maximum limit or cap on the benefits?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            1,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can we avail the BMT Club Membership benefits with other ongoing offers?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            2,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can I avail the benefits of BMT Club Membership for Task already booked?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            3,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Can I cancel or transfer the subscription?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            4,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "Are there any terms and conditions that I need to know?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            5,
          ),
          const Divider(color: Colors.black, thickness: 1),
          _buildFAQItem(
            "I want to know more about your BMT Superstar Club?",
            "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
            6,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String title, String content, int index) {
    bool isExpanded = expandedIndex == index;
    return Column(
      children: [
        InkWell(
          onTap: () {
            setState(() {
              expandedIndex = isExpanded ? null : index;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              content,
              style: appTextTheme.headlineSmall?.copyWith(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
