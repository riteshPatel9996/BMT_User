import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class BenefitsGrid extends StatelessWidget {
  final double maxWidth;

  const BenefitsGrid({
    required this.maxWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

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

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen
            ? screenSize.width * 0.05
            : isMediumScreen
                ? screenSize.width * 0.08
                : screenSize.width * 0.11,
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: benefits.map((benefit) {
          return Container(
            width: isSmallScreen
                ? maxWidth * 0.9
                : isMediumScreen
                    ? (maxWidth * 0.4)
                    : (maxWidth * 0.35),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFEA75)),
              color: const Color(0xFF62027E),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset(
                  benefit['icon']!,
                  height: 50,
                  width: 40,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        benefit['title']!,
                        style: appTextTheme.titleSmall?.copyWith(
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
                        ),
                      ),
                      verticalSpaceSmall,
                      Text(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        benefit['description']!,
                        style: appTextTheme.displaySmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}



class SignUpButtonWidget extends StatelessWidget {
  final double maxWidth;

  const SignUpButtonWidget({
    required this.maxWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

    return Column(
      children: [
        FittedBox(
          child: Text(
            " 🎉  Flat 80% off  🎉 ",
            style: appTextTheme.titleLarge
                ?.copyWith(color: Colors.white),
          ),
        ),
        verticalSpaceSmall,
        FittedBox(
          child: Text(
            "Limited-time Introductory Offer—Don’t miss out!",
            style: appTextTheme.displayMedium
                ?.copyWith(
                fontSize: 28,
                color: Colors.white),
          ),
        ),
        verticalSpaceSmall,
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(colors:[
              Color(0xffFFEA75),
              Color(0xffBD7611),
            ])
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0,horizontal: 65),
            child: Column(
              children: [
                Text("Sign up for just ₹999 ₹49  for 3 Months! ",style:appTextTheme.titleLarge),
                verticalSpaceSmall,
                Text("Save over ₹12,000 a year! ",style:appTextTheme.displayMedium?.copyWith(
                color: AppColors.primary
                ) ,),
              ],
            ),
          ),),
      ],
    );
  }
}


class BuildServiceCard extends StatelessWidget {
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

  const BuildServiceCard({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

    return    SizedBox(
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
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
          _buildServiceCard(
              'IKEA Assembly', 'Flat 30% off'),
        ],
      ),
    );
  }
}