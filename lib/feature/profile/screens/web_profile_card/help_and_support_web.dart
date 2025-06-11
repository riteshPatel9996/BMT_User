import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../core/utility/app_utiles.dart';
import '../../../../core/utility/design_utility.dart';
import '../sub_screens/help_and_support/account_related.dart';

class HelpAndSupportWeb extends StatefulWidget {
  const HelpAndSupportWeb({ super.key});

  @override
  State<HelpAndSupportWeb> createState() => _HelpAndSupportWebState();
}

class _HelpAndSupportWebState extends State<HelpAndSupportWeb> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
          const WalletScreenWidgets(),
          verticalSpaceSemiLarge,
          _buildSupportCard(
            isMobile: isMobile,
            icon: Icons.phone_outlined,
            title: "Call your personal relationship manager",
            content: "Ashish Dave | +91 82938 39384",
          ),
          verticalSpaceRegular,
          _buildSupportCard(
            isMobile: isMobile,
            icon: Icons.checklist_rtl_outlined,
            title: "Chat with us",
            content: "Next support executive is available in 2 min",
          ),
          verticalSpaceSemiLarge,
          // Help Categories
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.person,
            title: "Account related",
            onTap: () {
              AppUtils.showCustomDialog(
                context: context,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(SvgPaths.person,
                            color: Color(0xffCACACA)),
                        const SizedBox(width: 12),
                        Text('Account related',
                            style: appTextTheme.titleMedium),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: ListView.separated(
                        itemCount: 7,
                        separatorBuilder: (context, index) => const Divider(
                          color: Color(0xffCACACA),
                          thickness: 1,
                        ),
                        itemBuilder: (context, index) {
                          return ExpandableSection(
                            index: index,
                            expandedIndex: expandedIndex,
                            onToggle: (newIndex) {
                              setState(() {
                                expandedIndex = newIndex;
                              });
                            },
                            title:
                                "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                            expandedText:
                                "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed ",
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.book,
            title: "Getting your task done",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.wallet,
            title: "Payments & billing related",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.tickIcon,
            title: "Club membership",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.local_police,
            title: "BMT Assurance",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.group,
            title: "Our warranty",
            onTap: () {},
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Divider(
              color: Color(
                0xFFCACACA,
              ),
              height: 0,
            ),
          ),
          _buildHelpCategory(
            isTablet: isTablet,
            isMobile: isMobile,
            icon: SvgPaths.error,
            title: "Other queries",
            onTap: () {},
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }

  Widget _buildSupportCard(
      {required IconData icon,
      required String title,
      required String content,
      required bool isMobile,
      }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0XFFCACACA),
            child: Icon(icon, color: Colors.white),
          ),
          horizontalSpaceSmall,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.bodyMedium?.copyWith(
                    fontSize: isMobile ? 16 : 18, color: Colors.black),
              ),
              isMobile ? horizontalSpaceTiny : horizontalSpaceRegular,
              Text(
                content,
                style: appTextTheme.titleSmall?.copyWith(
                    color: const Color(0xFF6A6A6A),
                    fontSize: isMobile ? 14 : 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCategory({
    required String icon,
    required String title,
    required VoidCallback onTap,
    required bool isMobile,
    required bool isTablet,

  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          SvgPicture.asset(
            icon,
            color: const Color(0xffCACACA),
            height:isMobile ? 26: isTablet? 28: 30,
            width:isMobile ? 26: isTablet? 28:  30,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: appTextTheme.displayMedium
                  ?.copyWith(color: const Color(0xff6A6A6A), fontSize: isMobile ? 18: isTablet? 20: 22),
            ),
          ),
           Icon(
            Icons.arrow_forward_ios,
            color: const Color(0xff6A6A6A),
            size:isMobile ? 18: 20,
          ),
        ],
      ),
    );
  }
}
