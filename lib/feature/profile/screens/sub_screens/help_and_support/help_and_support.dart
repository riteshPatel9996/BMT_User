import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/wallet_card.dart';
import '../account_related.dart';

class HelpAndSupport extends StatelessWidget {
  const HelpAndSupport({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: SymmetricPadding(
            vertical: 24,
            horizontal: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.arrow_back_ios_new_rounded),
                    ),
                    horizontalSpaceSmall,
                    Text(
                      'Help & support',
                      style: appTextTheme.titleSmall,
                    ),
                  ],
                ),
                verticalSpaceMedium,
                Row(
                  children: [
                    Expanded(
                      child: WalletCard(
                          startColor: const Color(0xff61007D),
                          endColor: const Color(0xffB000E3),
                          subtitle: "Savings ₹1,200",
                          action: "Explore benefits",
                          icon: Icons.chevron_right,
                          isTrue: true,
                          isPrice: false,
                          isTitle: false),
                    ),
                    horizontalSpaceSmall,
                    Expanded(
                      child: WalletCard(
                          startColor: const Color(0xffFFBB00),
                          endColor: const Color(0xffFF9800),
                          title: "Your wallet balance",
                          subtitle: "₹0",
                          action: "Add money",
                          icon: Icons.chevron_right,
                          isTrue: false,
                          isPrice: false,
                          isTitle: false),
                    ),
                  ],
                ),
                verticalSpaceMedium,
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0XFFCACACA),
                        child: Icon(Icons.phone_outlined, color: Colors.white),
                      ),
                      horizontalSpaceSmall,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Call your personal relationship manager',
                            style: appTextTheme.titleSmall
                                ?.copyWith(fontSize: 14, color: Colors.black),
                          ),
                          verticalSpaceTiny,
                          Text(
                            'Ashish | +91 82938 39384',
                            style: appTextTheme.titleSmall?.copyWith(
                                color: const Color(0xFF6A6A6A), fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                verticalSpaceSmall,
          
                // Chat Support Section
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Color(0XFFCACACA),
                        child: Icon(Icons.chat_rounded, color: Colors.white),
                      ),
                      horizontalSpaceSmall,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chat with us',
                            style: appTextTheme.titleSmall
                                ?.copyWith(fontSize: 14, color: Colors.black),
                          ),
                          verticalSpaceTiny,
                          Text(
                            'Next support executive available in 2 min',
                            style: appTextTheme.titleSmall?.copyWith(
                                color: const Color(0xFF6A6A6A), fontSize: 14),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                verticalSpaceMedium,
          
                // Help Categories
                _buildHelpCategory(
                  'Account related',
                  SvgPaths.person,
                  () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>const AccountRelated() ));
                  },
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Getting your task done',
                  SvgPaths.person,
                  () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Payments & billing related',
                  SvgPaths.person,
                  () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Club membership',
                  SvgPaths.person,
                  () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'BMT Assurance',
                  SvgPaths.person,
                  () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Our warranty',
                  SvgPaths.person,
                  () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Other queries',
                  SvgPaths.person,
                  () {},
                ),
                verticalSpaceMedium
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpCategory(String title, String icon, Function() onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              height: 32,
              width: 32,
            ),
            horizontalSpaceSmall,
            Text(
              title,
              style: appTextTheme.bodySmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded,size: 20,color: Color(0xff6A6A6A),)
          ],
        ),
      ),
    );
  }
}
