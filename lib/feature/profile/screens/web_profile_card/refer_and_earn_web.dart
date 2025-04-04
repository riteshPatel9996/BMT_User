import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/faq_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class ReferAndEarnWeb extends StatefulWidget {
  const ReferAndEarnWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<ReferAndEarnWeb> createState() => _ReferAndEarnWebState();
}

class _ReferAndEarnWebState extends State<ReferAndEarnWeb> {
  final TextEditingController _phoneController = TextEditingController();
  int? expandedIndex;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WalletScreenWidgets(maxWidth: widget.maxWidth),
        SizedBox(
          height: 40,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: 450,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: <Color>[
                    Color(0xffFFBB00),
                    Color(0xffFF9800),
                  ]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(SvgPaths.rupee),
                        const SizedBox(
                          width: 16,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Earned through referrals",
                                style: appTextTheme.titleSmall
                                    ?.copyWith(color: Colors.white),
                              ),
                              Text(
                                "₹ 0",
                                style: appTextTheme.titleLarge?.copyWith(
                                    fontSize: 48, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(
                      color: Colors.white,
                      thickness: 1,
                    ),
                    Text(
                      "Cash in every time you bring a buddy to our task master tribe. Use your earnings for any service booking!",
                      style:
                          appTextTheme.bodySmall?.copyWith(color: Colors.white),
                    )
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 32,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "It's like free money!",
                    style: appTextTheme.titleMedium,
                  ),
                  verticalSpaceMedium,
                  _buildBenefitRow(
                    "Earn ₹50 cashback when a friend orders with your code!",
                  ),
                  verticalSpaceTiny,
                  _buildDivider(),
                  verticalSpaceTiny,
                  _buildBenefitRow(
                    "They get ₹100 off + a free DIY kit on their first order",
                  ),
                  verticalSpaceTiny,
                  _buildDivider(),
                  verticalSpaceTiny,
                  _buildBenefitRow(
                    "Bag upto ₹2500 on your first 25 successful referrals!",
                  ),

                  verticalSpaceMedium,
                  // Phone Input Field
                ],
              ),
            ),
          ],
        ),
        verticalSpaceMedium,
        TextField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 25.0),
              child: Text("Invite",style: appTextTheme.titleMedium
                  ?.copyWith(decoration: TextDecoration.underline),),
            ),
            prefixIcon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    SvgPaths.partner,
                    color: Color(0xffCACACA),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "+91",
                    style: appTextTheme.titleMedium
                        ?.copyWith(color: const Color(0xffCACACA)),
                  ),
                ],
              ),
            ),
            hintText: "Enter your friend's phone number",
            hintStyle: appTextTheme.displayMedium?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
          ),
        ),
        verticalSpaceLarge,
        Text(
          "Frequently Asked Questions",
          style: appTextTheme.titleMedium?.copyWith(color: Color(0xff6A6A6A)),
        ),
        verticalSpaceMedium,
        FAQWidget()
      ],
    );
  }

  Widget _buildDivider() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 15.0),
          child: Text(
            "|",
            style: TextStyle(fontSize: 20, color: Color(0xffFF9800)),
          ),
        ),
        SizedBox(
          width: 20,
        ),
        Expanded(
          child: Divider(
            color: Color(0xffCACACA),
            thickness: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitRow(String text) {
    return Row(
      children: [
        Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(width: 1, color: Color(0xffFF9800)),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(
              SvgPaths.logo,
              color: const Color(0xffFF9800),
            )),
        horizontalSpaceSmall,
        Expanded(
          child: Text(
            text,
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xff6A6A6A),
            ),
          ),
        ),
      ],
    );
  }

}
