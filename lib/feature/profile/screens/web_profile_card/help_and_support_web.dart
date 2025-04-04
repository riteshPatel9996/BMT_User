import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utility/app_utiles.dart';
import '../../../../core/utility/design_utility.dart';
import '../sub_screens/help_and_support/account_related.dart';

class HelpAndSupportWeb extends StatefulWidget {
  const HelpAndSupportWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<HelpAndSupportWeb> createState() => _HelpAndSupportWebState();
}

class _HelpAndSupportWebState extends State<HelpAndSupportWeb> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = widget.maxWidth < 768;
    final contentWidth = isSmallScreen ? widget.maxWidth : widget.maxWidth * 0.85;

    return SingleChildScrollView(
      child: Center(
        child: Container(
          width: contentWidth,
          padding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 16 : 24,
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WalletScreenWidgets(
                maxWidth:widget.maxWidth,
              ),
              verticalSpaceRegular,
              _buildSupportCard(
                icon: Icons.phone_outlined,
                title: "Call your personal relationship manager",
                content: "Ashish Dave | +91 82938 39384",
              ),
              const SizedBox(height: 16),
              _buildSupportCard(
                icon: Icons.checklist_rtl_outlined,
                title: "Chat with us",
                content: "Next support executive is available in 2 min",
              ),
              const SizedBox(height: 24),

              // Help Categories
              _buildHelpCategory(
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
                            SvgPicture.asset(SvgPaths.person, color:Color(0xffCACACA)),
                            const SizedBox(width: 12),
                            Text(
                                'Account related',
                                style: appTextTheme.titleMedium
                            ),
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
          const Divider(
            color: Color(0xFFCACACA),
          ),
            _buildHelpCategory(
                icon: SvgPaths.book,
                title: "Getting your task done",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xFFCACACA),
              ),              _buildHelpCategory(
                icon: SvgPaths.wallet,
                title: "Payments & billing related",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xFFCACACA),
              ),              _buildHelpCategory(
                icon: SvgPaths.tickIcon,
                title: "Club membership",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xFFCACACA),
              ),              _buildHelpCategory(
                icon: SvgPaths.local_police,
                title: "BMT Assurance",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xFFCACACA),
              ),              _buildHelpCategory(
                icon:  SvgPaths.group,
                title: "Our warranty",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xFFCACACA),
              ),              _buildHelpCategory(
                icon:  SvgPaths.error,
                title: "Other queries",
                onTap: () {},
              ),
              verticalSpaceRegular,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupportCard({
    required IconData icon,
    required String title,
    required String content,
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
                style: appTextTheme.titleSmall
                    ?.copyWith(fontSize: 18, color: Colors.black),
              ),
              horizontalSpaceTiny,
              Text(
                content,
                style: appTextTheme.titleSmall?.copyWith(
                    color: const Color(0xFF6A6A6A), fontSize: 16),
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
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            SvgPicture.asset(icon,color: const Color(0xffCACACA),height: 30,width: 30,),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: appTextTheme.displayMedium?.copyWith(
                  color: const Color(0xff6A6A6A),
                  fontSize: 18
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xff6A6A6A),size: 20,),
          ],
        ),
      ),
    );
  }
}
