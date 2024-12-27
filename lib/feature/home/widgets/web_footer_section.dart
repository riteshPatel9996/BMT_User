import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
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
                if (!isMobile) _buildStoreButtonsMobileLayout(true),
                if (isMobile) _buildStoreButtonsDesktopLayout(true),
                const SizedBox(height: 24),
              ],
            )
          else if (!isMobile)
            _buildStoreButtonsMobileLayout(false)
          else
            _buildStoreButtonsDesktopLayout(false),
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
                _buildFooterSection('Your account', _yourAccountLinks),
                _buildFooterSection('For businesses', _businessLinks),
                _buildFooterSection('Contact us', _contactLinks),
                _buildFooterSection('Company', _companyLinks),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                    child:
                        _buildFooterSection('Your account', _yourAccountLinks)),
                Expanded(
                    child:
                        _buildFooterSection('For businesses', _businessLinks)),
                Expanded(
                    child: _buildFooterSection('Contact us', _contactLinks)),
                Expanded(child: _buildFooterSection('Company', _companyLinks)),
              ],
            ),
          const SizedBox(height: 32),
          Divider(
            color: AppColors.greyColor2,
            thickness: 0.6,
          ),
          // Copyright section
          if (width < kTabletBreakpoint)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildCopyrightItems(),
            )
          else
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 5,
              children: _buildCopyrightItems(),
            ),
        ],
      ),
    );
  }

  Widget _footerLink(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () {},
        child: Text(
          text,
          style: appTextTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w400,
            color: const Color(0XFF222222),
          ),
        ),
      ),
    );
  }

  Widget _buildStoreButtonsMobileLayout(bool isBlack) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          children: [
            _buildStoreButton(SvgPaths.appStoreIcon, 'App Store', isBlack),
            const SizedBox(width: 12),
            _buildStoreButton(SvgPaths.playStoreIcon, 'Google Play', isBlack),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            GradientText(
              'Follow us',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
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

  Widget _buildStoreButtonsDesktopLayout(bool isBlack) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        Row(
          children: [
            _buildStoreButton(SvgPaths.appStoreIcon, 'App Store', isBlack),
            const SizedBox(width: 12),
            _buildStoreButton(SvgPaths.playStoreIcon, 'Google Play', isBlack),
          ],
        ),
        verticalSpaceRegular,
        Row(
          children: [
            GradientText(
              'Follow us',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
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

  Widget _buildStoreButton(String iconPath, String text, bool isBlack) {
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
                    fontSize: 10),
              ),
              Text(
                text,
                style: appTextTheme.bodyMedium?.copyWith(
                    color: isBlack ? AppColors.blackColor2 : Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooterSection(String title, List<String> links) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          ...links.map((link) => _footerLink(link)),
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

  List<Widget> _buildCopyrightItems() {
    return [
      _footerLink('© Copyright 2024 BookMyTask - All right reserved'),
      Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, fontWeight: FontWeight.w300)),
      _footerLink('Terms of service'),
      Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, fontWeight: FontWeight.w300)),
      _footerLink('Privacy Policy'),
      Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, fontWeight: FontWeight.w300)),
      _footerLink('Terms & Conditions'),
      Text('|',
          style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.greyColor2, fontWeight: FontWeight.w300)),
      _footerLink('Anti-discriminatory Policy'),
    ];
  }
}
