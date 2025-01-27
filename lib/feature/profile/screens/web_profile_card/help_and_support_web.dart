import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utility/design_utility.dart';
import 'dialogs/account_related_dialog.dart';

class HelpAndSupportWeb extends StatefulWidget {
  const HelpAndSupportWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<HelpAndSupportWeb> createState() => _HelpAndSupportWebState();
}

class _HelpAndSupportWebState extends State<HelpAndSupportWeb> {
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
                  showDialog(
                    context: context,
                    builder: (context) => const AccountRelatedDialog(),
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
            backgroundColor: Color(0XFFCACACA),
            child: Icon(icon, color: Colors.white),
          ),
          SizedBox(width: 8,),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.titleSmall
                    ?.copyWith(fontSize: 18, color: Colors.black),
              ),
              SizedBox(height: 4,),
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
            SvgPicture.asset(icon,color: const Color(0xffCACACA),),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: appTextTheme.displayMedium?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Color(0xff6A6A6A)),
          ],
        ),
      ),
    );
  }
}
