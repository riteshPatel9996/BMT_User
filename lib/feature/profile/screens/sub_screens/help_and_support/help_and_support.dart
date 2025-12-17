import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/utility/url_launcher_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/wallet_card_section_widget.dart';
import 'account_related.dart';
import 'getting_your_task_done.dart';
import 'payment_and_billing.dart';
import 'club_membership.dart';
import 'bmt_assurance.dart';

@RoutePage()
class HelpAndSupportPage extends StatelessWidget {
  const HelpAndSupportPage({super.key});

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
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                    ),
                    horizontalSpaceTiny,
                    Text(
                      'Help & support',
                      style: appTextTheme.titleSmall,
                    ),
                  ],
                ),
                verticalSpaceMedium,
                const WalletCardSectionWidget(
                  showRow: false,
                ),
                verticalSpaceMedium,
                _buildSupportCard(
                  icon: Icons.phone_outlined,
                  title: "Call your personal relationship manager",
                  content: "Ashish | +91 82938 39384",
                  onTap: () {
                    UrlLauncherUtility.launchPhoneDialer(
                        "+918293839384", context);
                  },
                ),
                verticalSpaceSmall,
                _buildSupportCard(
                  icon: SvgPaths.checklistPurple,
                  title: "Chat with us",
                  content: "Next support executive is available in 2 min",
                  onTap: () {
                    UrlLauncherUtility.launchBookMyTaskWhatsApp(context);
                  },
                ),
                verticalSpaceSmall,
                _buildHelpCategory(
                  'Account related',
                  SvgPaths.person,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AccountRelated(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Getting your task done',
                  SvgPaths.book,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const GettingYourTaskDone(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Payments & billing related',
                  SvgPaths.wallet,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const PaymentAndBilling(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Club membership',
                  SvgPaths.tickIcon,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ClubMembership(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'BMT Assurance',
                  SvgPaths.local_police,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const BmtAssurance(),
                      ),
                    );
                  },
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Our warranty',
                  SvgPaths.group,
                  () {},
                ),
                const Divider(
                  height: 0,
                  color: Color(0xff6A6A6A),
                ),
                _buildHelpCategory(
                  'Other queries',
                  SvgPaths.error,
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

  Widget _buildSupportCard({
    required dynamic icon,
    required String title,
    required String content,
    Function()? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0XFFCACACA),
                borderRadius: BorderRadius.circular(100),
              ),
              child: icon is IconData
                  ? Icon(icon, color: Colors.white, size: 20)
                  : SvgPicture.asset(
                      icon,
                      color: Colors.white,
                      height: 20,
                      width: 20,
                    ),
            ),
            horizontalSpaceSmall,
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appTextTheme.titleSmall
                        ?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: Colors.black),
                  ),
                  verticalSpaceTiny,
                  content.contains("+91 82938 39384")
                      ? RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Ashish | ",
                                style: appTextTheme.titleSmall?.copyWith(
                                  color: Color(0xFF6A6A6A), fontSize: kIsWeb ? 14 : 14.sp,
                                ),
                              ),
                              TextSpan(
                                text: "+91 82938 39384",
                                style: appTextTheme.titleSmall?.copyWith(
                                  color: Color(0xFF6A6A6A), fontSize: kIsWeb ? 14 : 14.sp,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        )
                      : Text(
                          content,
                          style: appTextTheme.titleSmall?.copyWith(
                              color: Color(0xFF6A6A6A), fontSize: kIsWeb ? 14 : 14.sp),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCategory(String title, String icon, Function() onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          children: [
            SvgPicture.asset(
              icon,
              color: const Color(0xffCACACA),
              height: 30,
              width: 30,
            ),
            horizontalSpaceSmall,
            Text(
              title,
              style: appTextTheme.bodySmall
                  ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: const Color(0xff6A6A6A)),
            ),
            const Spacer(),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: Color(0xff6A6A6A),
            )
          ],
        ),
      ),
    );
  }
}
