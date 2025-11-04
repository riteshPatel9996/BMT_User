import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

import '../../../core/utility/url_launcher_utility.dart';

class WebFooterSection extends StatelessWidget {
  const WebFooterSection({super.key});

  // Footer link lists - static and const
  static const List<String> _yourAccountLinks = [
    'Refer & Earn',
    'Wallet Balance Tab',
    'Your account',
    'Your Orders',
    'Send Feedback',
  ];

  static const List<String> _businessLinks = [
    'Explore benefits',
    'Partner with us',
    'Contact our enterprise team',
  ];

  static const List<String> _contactLinks = [
    'hello@bookmytask.com',
    '1800 3000 5149',
    'WhatsApp',
    'Partner with us',
  ];

  static const List<String> _companyLinks = [
    'About us',
    'Help & support',
    'Reviews',
    'Careers',
    'BMT Goals',
    'Trust, safety, & reliability',
    'BMT Team',
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Adjust horizontal padding based on screen width
    final horizontalPadding = isMobile 
        ? 16.0 
        : isTablet 
            ? screenWidth * 0.05
            : 121.0;
    
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Store and social buttons
        isTablet && isMobile
            ? _buildMobileStoreAndSocial(context)
            : isTablet
                ? _buildTabletStoreAndSocial(context)
                : _buildDesktopStoreAndSocial(context),
        
        verticalSpaceMedium,
        const Divider(color: AppColors.orangeColor, thickness: 1.3),
        verticalSpaceRegular,
        
        // Footer links
        isTablet
            ? _buildMobileFooterLinks(context, isMobile)
            : _buildDesktopFooterLinks(context),
        
        const SizedBox(height: 32),
        const Divider(color: AppColors.greyColor2, thickness: 0.6),
        
        // Copyright section
        isTablet
            ? _buildMobileCopyright(context, isMobile)
            : _buildDesktopCopyright(context),
      ],
    );
    
    // For web (not tablet or mobile), wrap in a ConstrainedBox to prevent overflow
    final wrappedContent = !isTablet
        ? ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1400),
            child: content,
          )
        : (isTablet ? SingleChildScrollView(child: content) : content);
    
    return Container(
      width: screenWidth,
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 24,
      ),
      color: Colors.white,
      child: wrappedContent,
    );
  }
  
  // STORE AND SOCIAL MEDIA SECTION
  Widget _buildDesktopStoreAndSocial(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
      Wrap(
      spacing: 8,
      runSpacing: 8,
      children:  [
        InkWell(
          onTap: (){
            const url =
                "https://apps.apple.com/in/app/bmt-book-my-task/id6746551804";
            UrlLauncherUtility.launchStore(context, url);
          },
          child: _buildStoreButton(
              context, SvgPaths.appStoreIcon, 'App Store', false),
        ),
        const SizedBox(width: 12),
        InkWell(
          onTap: (){
            const url =
                "https://play.google.com/store/apps/details?id=com.bookmytask.com&pcampaignid=web_share";
            UrlLauncherUtility.launchStore(context, url);
          },
            child: _buildStoreButton(context, SvgPaths.playStoreIcon, 'Google Play', false)),
      ]),
        // Important: Wrap in Flexible to prevent overflow in web
        Flexible(child: _buildSocialButtons(context, false)),
      ],
    );
  }
  
  Widget _buildTabletStoreAndSocial(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Store Buttons Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // App Buttons
            Row(
              children: [
                InkWell(
                    onTap: (){
                      const url =
                          "https://apps.apple.com/in/app/bmt-book-my-task/id6746551804";
                      UrlLauncherUtility.launchStore(context, url);
                    },
                    child: _buildStoreButton(context, SvgPaths.appStoreIcon, 'App Store', true)),
                const SizedBox(width: 8),
                InkWell(
                    onTap: (){
                      const url =
                          "https://play.google.com/store/apps/details?id=com.bookmytask.com&pcampaignid=web_share";
                      UrlLauncherUtility.launchStore(context, url);
                    },
                    child: _buildStoreButton(context, SvgPaths.playStoreIcon, 'Google Play', true)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Social Buttons in ScrollView
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _buildSocialButtons(context, true),
        ),
      ],
    );
  }
  
  Widget _buildMobileStoreAndSocial(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Flexible store buttons
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              InkWell(
                  onTap: (){
                    const url =
                        "https://apps.apple.com/in/app/bmt-book-my-task/id6746551804";
                    UrlLauncherUtility.launchStore(context, url);
                  },
                  child: _buildStoreButton(context, SvgPaths.appStoreIcon, 'App Store', true)),
              const SizedBox(width: 8),
              InkWell(
                  onTap: (){
                    const url =
                        "https://play.google.com/store/apps/details?id=com.bookmytask.com&pcampaignid=web_share";
                    UrlLauncherUtility.launchStore(context, url);
                  },
                  child: _buildStoreButton(context, SvgPaths.playStoreIcon, 'Google Play', true)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Social buttons in a scrollable row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _buildSocialButtons(context, true),
        ),
      ],
    );
  }
  
  Widget _buildSocialButtons(BuildContext context, bool isSmallScreen) {
    final size = isSmallScreen ? 24.0 : 48.0;
    final fontSize = isSmallScreen ? 16.0 : 24.0;
    final spacing = isSmallScreen ? 8.0 : 16.0;
    
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Follow us",  style: appTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            fontSize: fontSize,)),
          // GradientText(
          //   'Follow us',
          //   style: appTextTheme.titleMedium?.copyWith(
          //     fontWeight: FontWeight.w700,
          //     fontSize: fontSize,
          //   ),
          //   colors: const [
          //     Color(0xFF61007D),
          //     Color(0xFFB000E3),
          //   ],
          // ),
          SizedBox(width: spacing),
          _buildSocialIcon(SvgPaths.twitterIcon, size),
          SizedBox(width: spacing),
          _buildSocialIcon(SvgPaths.whatsappIcon, size),
          SizedBox(width: spacing),
          _buildSocialIcon(SvgPaths.facebookIcon, size),
          SizedBox(width: spacing),
          _buildSocialIcon(SvgPaths.instagramIcon, size),
          SizedBox(width: spacing),
          _buildSocialIcon(SvgPaths.linkedinIcon, size),
        ],
      ),
    );
  }
  
  // FOOTER LINKS SECTION
  Widget _buildDesktopFooterLinks(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildFooterSection(context, 'Your account', _yourAccountLinks, false)),
        Expanded(child: _buildFooterSection(context, 'For businesses', _businessLinks, false)),
        Expanded(child: _buildFooterSection(context, 'Contact us', _contactLinks, false)),
        Expanded(child: _buildFooterSection(context, 'Company', _companyLinks, false)),
      ],
    );
  }
  
  Widget _buildMobileFooterLinks(BuildContext context, bool isMobile) {
    const isSmallScreen = true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFooterSection(context, 'Your account', _yourAccountLinks, isSmallScreen),
        _buildFooterSection(context, 'For businesses', _businessLinks, isSmallScreen),
        _buildFooterSection(context, 'Contact us', _contactLinks, isSmallScreen),
        _buildFooterSection(context, 'Company', _companyLinks, isSmallScreen),
      ],
    );
  }
  
  // COPYRIGHT SECTION
  Widget _buildDesktopCopyright(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: _buildCopyrightItems(context, false),
      ),
    );
  }
  
  Widget _buildMobileCopyright(BuildContext context, bool isMobile) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _buildCopyrightItems(context, true),
      ),
    );
  }
  
  // HELPERS
  Widget _buildStoreButton(BuildContext context, String iconPath, String text, bool isSmallScreen) {
    final isVerySmallScreen = isSmallScreen && MediaQuery.of(context).size.width < 360;
    
    // Adjust sizes based on screen
    final horizontalPadding = isVerySmallScreen ? 10.0 : (isSmallScreen ? 12.0 : 19.0);
    final verticalPadding = isVerySmallScreen ? 4.0 : (isSmallScreen ? 5.0 : 8.0);
    final iconSize = isVerySmallScreen ? 20.0 : (isSmallScreen ? 22.0 : 30.0);
    final smallTextSize = isVerySmallScreen ? 6.0 : (isSmallScreen ? 8.0 : 12.0);
    final largeTextSize = isVerySmallScreen ? 10.0 : (isSmallScreen ? 12.0 : 20.0);
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath,
            width: iconSize,
            height: iconSize,
            color: Colors.white,
          ),
          SizedBox(width: isVerySmallScreen ? 2 : 4),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GET IT ON',
                style: appTextTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontSize: smallTextSize,
                ),
              ),
              Text(
                text,
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontSize: largeTextSize,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(String iconPath, double size) {
    return InkWell(
      onTap: () {},
      child: SvgPicture.asset(
        iconPath,
        width: size,
        height: size,
        color: AppColors.greyColor2,
      ),
    );
  }

  Widget _buildFooterSection(BuildContext context, String title, List<String> links, bool isSmallScreen) {
    final verticalPadding = isSmallScreen ? 8.0 : 16.0;
    final titleSize = isSmallScreen ? 16.0 : 24.0;
    final gapHeight = isSmallScreen ? 8.0 : 16.0;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary, 
              fontWeight: FontWeight.w700,
              fontSize: titleSize,
            ),
          ),
          SizedBox(height: gapHeight),
          ...links.map((link) => _footerLink(context, link, isSmallScreen)),
        ],
      ),
    );
  }

  Widget _footerLink(BuildContext context, String text, bool isSmallScreen) {
    final isVerySmallScreen = isSmallScreen && MediaQuery.of(context).size.width < 360;
    final fontSize = isVerySmallScreen ? 12.0 : (isSmallScreen ? 14.0 : 18.0);
    final verticalPadding = isSmallScreen ? 2.0 : 4.0;
    
    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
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
            fontSize: fontSize,
            decoration: text == 'WhatsApp' ? TextDecoration.underline : null,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildCopyrightItems(BuildContext context, bool isSmallScreen) {
    final isVerySmallScreen = isSmallScreen && MediaQuery.of(context).size.width < 360;
    final fontSize = isVerySmallScreen ? 10.0 : (isSmallScreen ? 12.0 : 14.0);
    
    final textStyle = appTextTheme.bodyMedium?.copyWith(
      color: AppColors.greyColor2, 
      fontWeight: FontWeight.w300,
      fontSize: fontSize,
    );
    
    final divider = isSmallScreen 
        ? const SizedBox(width: 8) 
        : Text('|', style: textStyle);
    
    return [
      _footerLink(context, '© Copyright 2024 BookMyTask - All right reserved', isSmallScreen),
      divider,
      _footerLink(context, 'Terms of service', isSmallScreen),
      divider,
      _footerLink(context, 'Privacy Policy', isSmallScreen),
      divider,
      _footerLink(context, 'Terms & Conditions', isSmallScreen),
      divider,
      _footerLink(context, 'Anti-discriminatory Policy', isSmallScreen),
    ];
  }
}
