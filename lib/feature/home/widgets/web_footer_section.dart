import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/about_us/about_us_screen.dart';
import 'package:bookmytask/feature/home/screens/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class WebFooterSection extends StatelessWidget {
  WebFooterSection({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    // Font size reducer for smaller screens
    final fontSizeReducer = isMobile ? 2.0 : 0.0;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: MediaQuery.of(context).size.width * 0.1,
        vertical: 24,
      ),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Store and social buttons
          if (width < kTabletBreakpoint)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isMobile) _buildStoreButtonsMobileLayout(true, fontSizeReducer),
                if (isMobile) _buildStoreButtonsDesktopLayout(true, fontSizeReducer),
                const SizedBox(height: 24),
              ],
            )
          else if (!isMobile)
            _buildStoreButtonsMobileLayout(false, fontSizeReducer)
          else
            _buildStoreButtonsDesktopLayout(false, fontSizeReducer),
          verticalSpaceMedium,
          const Divider(
            color: AppColors.orangeColor,
            thickness: 1.3,
          ),
          verticalSpaceRegular,
          // Footer links
          if (width < kTabletBreakpoint)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFooterSection(context, 'Your account', _yourAccountLinks, fontSizeReducer),
                _buildFooterSection(context, 'For businesses', _businessLinks, fontSizeReducer),
                _buildFooterSection(context, 'Contact us', _contactLinks, fontSizeReducer),
                _buildFooterSection(context, 'Company', _companyLinks, fontSizeReducer),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child: _buildFooterSection(
                        context, 'Your account', _yourAccountLinks, fontSizeReducer)),
                Expanded(
                    child: _buildFooterSection(
                        context, 'For businesses', _businessLinks, fontSizeReducer)),
                Expanded(
                    child:
                        _buildFooterSection(context, 'Contact us', _contactLinks, fontSizeReducer)),
                Expanded(
                    child:
                        _buildFooterSection(context, 'Company', _companyLinks, fontSizeReducer)),
              ],
            ),
          const SizedBox(height: 32),
          const Divider(
            color: AppColors.greyColor2,
            thickness: 0.6,
          ),
          // Copyright section
          if (width < kTabletBreakpoint)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildCopyrightItems(context, fontSizeReducer,isMobile),
            )
          else
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              children: _buildCopyrightItems(context, fontSizeReducer,isMobile),
            ),
        ],
      ),
    );
  }

  Widget _footerLink(String text, BuildContext context, double fontSizeReducer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () {
          if (text == 'About us') {
            context.router.push(const AboutRoute());
          }
        },
        child: Text(
          text,
          style: appTextTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w400,
            color: const Color(0XFF222222),
            fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer,
          ),
        ),
      ),
    );
  }

  Widget _buildStoreButtonsMobileLayout(bool isBlack, double fontSizeReducer) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          children: [
            _buildStoreButton(SvgPaths.appStoreIcon, 'App Store', isBlack, fontSizeReducer),
            const SizedBox(width: 12),
            _buildStoreButton(SvgPaths.playStoreIcon, 'Google Play', isBlack, fontSizeReducer),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            GradientText(
              'Follow us',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: (appTextTheme.titleMedium?.fontSize ?? 24) - fontSizeReducer,
              ),
              colors: const [
                Color(0xFF61007D), // Medium purple
                Color(0xFFB000E3),
              ],
            ),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.twitterIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.whatsappIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.facebookIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.instagramIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.linkedinIcon),
          ],
        ),
      ],
    );
  }

  Widget _buildStoreButtonsDesktopLayout(bool isBlack, double fontSizeReducer) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          children: [
            _buildStoreButton(SvgPaths.appStoreIcon, 'App Store', isBlack, fontSizeReducer),
            const SizedBox(width: 12),
            _buildStoreButton(SvgPaths.playStoreIcon, 'Google Play', isBlack, fontSizeReducer),
          ],
        ),
        verticalSpaceRegular,
        Row(
          children: [
            GradientText(
              'Follow us',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: (appTextTheme.titleMedium?.fontSize ?? 24) - fontSizeReducer,
              ),
              colors: const [
                Color(0xFF61007D), // Medium purple
                Color(0xFFB000E3),
              ],
            ),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.twitterIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.whatsappIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.facebookIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.instagramIcon),
            const SizedBox(width: 12),
            _buildSocialIcon(SvgPaths.linkedinIcon),
          ],
        ),
      ],
    );
  }

  Widget _buildSocialIcon(String iconPath) {
    return InkWell(
      onTap: () {},
      child: SvgPicture.asset(
        iconPath,
        width: 40,
        height: 40,
        color: AppColors.greyColor2,
      ),
    );
  }

  Widget _buildStoreButton(String iconPath, String text, bool isBlack, double fontSizeReducer) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
      decoration: BoxDecoration(
        color: isBlack ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 30,
            height: 30,
            color: isBlack ? AppColors.blackColor2 : Colors.white,
          ),
          SizedBox(width: 2.sp),
          Column(
            children: [
              Text(
                'Download on the',
                style: appTextTheme.headlineSmall?.copyWith(
                    color: isBlack ? AppColors.blackColor2 : Colors.white,
                    fontSize: (10 - fontSizeReducer).clamp(8, 10)),
              ),
              Text(
                text,
                style: appTextTheme.bodyMedium?.copyWith(
                    color: isBlack ? AppColors.blackColor2 : Colors.white,
                    fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSection(BuildContext context, String title, List<String> links, double fontSizeReducer) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary, 
                fontWeight: FontWeight.w700,
                fontSize: (appTextTheme.titleMedium?.fontSize ?? 24) - fontSizeReducer),
          ),
          const SizedBox(height: 16),
          ...links.map((link) => _footerLink(link, context, fontSizeReducer)),
        ],
      ),
    );
  }

  // Footer link lists
  final _yourAccountLinks = [
    'Refer & Earn',
    'Wallet Balance Tab',
    'Your account',
    'Your Orders',
    'Send Feedback',
  ];

  final _businessLinks = [
    'Explore benefits',
    'Partner with us',
    'Contact our enterprise team',
  ];

  final _contactLinks = [
    'hello@bookmytask.com',
    '1800 3000 5149',
    'WhatsApp',
    'Partner with us',
  ];

  final _companyLinks = [
    'About us',
    'Help & support',
    'Reviews',
    'Careers',
    'BMT Goals',
    'Trust, safety, & reliability',
    'BMT Team',
  ];

  List<Widget> _buildCopyrightItems(BuildContext context, double fontSizeReducer, bool isMobile) {
    return [
      _footerLink('© Copyright 2024 BookMyTask - All right reserved', context, fontSizeReducer),
      isMobile ? const SizedBox.shrink() :   Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, 
              fontWeight: FontWeight.w300,
              fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer)),
      _footerLink('Terms of service', context, fontSizeReducer),
      isMobile ? const SizedBox.shrink() :    Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, 
              fontWeight: FontWeight.w300,
              fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer)),
      _footerLink('Privacy Policy', context, fontSizeReducer),
      isMobile ? const SizedBox.shrink() :Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, 
              fontWeight: FontWeight.w300,
              fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer)),
      _footerLink('Terms & Conditions', context, fontSizeReducer),
      isMobile ? const SizedBox.shrink() :   Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, 
              fontWeight: FontWeight.w300,
              fontSize: (appTextTheme.bodyMedium?.fontSize ?? 18) - fontSizeReducer)),
      _footerLink('Anti-discriminatory Policy', context, fontSizeReducer),
    ];
  }
}
