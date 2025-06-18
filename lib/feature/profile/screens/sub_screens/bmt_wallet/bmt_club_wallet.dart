import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/contact_details_widget.dart';
import '../../../widgets/wallet_card.dart';
import '../help_and_support/account_related.dart';

@RoutePage()
class BmtClubWalletPage extends StatefulWidget {
  const BmtClubWalletPage({super.key});

  @override
  State<BmtClubWalletPage> createState() => _ReferAndEarnState();
}

class _ReferAndEarnState extends State<BmtClubWalletPage> {
  int? expandedIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: SymmetricPadding(
            vertical: 24,
            horizontal: 16,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back_ios_new_rounded),
                  ),
                  Text(
                    "Refer & earn",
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
                      startColor: Color(0xffF2F2F2),
                      endColor: Color(0xffF2F2F2),
                      title: "Earned via referrals",
                      subtitle: "₹0",
                      action: "Start earning",
                      icon: Icons.chevron_right,
                      isTrue: false,
                      isTitle: true,
                      isPrice: false,
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              // Amount Input Section
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.currency_rupee,
                    color: Color(0XFFCACACA),
                  ),
                  hintText: '1000',
                  hintStyle: appTextTheme.titleSmall
                      ?.copyWith(color: const Color(0xff6A6A6A)),
                  suffixIcon: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 13),
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      'Add money',
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: Colors.white),
                    ),
                  ),
                ),
              ),
              verticalSpaceRegular,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildAmountChip("₹500"),
                  _buildAmountChip("₹1000", isSelected: true),
                  _buildAmountChip("₹2000"),
                  _buildAmountChip("₹5000"),
                ],
              ),
              verticalSpaceRegular,
              Row(
                children: [
                  Text(
                    "Got a sweet deal? ",
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: Color(0xff6A6A6A)),
                  ),
                  InkWell(
                    onTap: (){
                      // RatingModalSheet.couponCode(context);
                    },
                    child: Text(
                      "Cash in your coupon now!",
                      style: appTextTheme.titleSmall?.copyWith(
                        color: AppColors.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
              verticalSpaceMedium,
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: <Color>[
                    Color(0xffFFBB00),
                    Color(0xffFF9800),
                  ]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    SvgPicture.asset(SvgPaths.rupee),
                    horizontalSpaceRegular,
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Your wallet balance",
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: Colors.white),
                        ),
                        Text(
                          "₹2,000",
                          style: appTextTheme.titleLarge
                              ?.copyWith(fontSize: 48, color: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              verticalSpaceMedium,
              const ClubCard(),
              verticalSpaceMedium,
              Text(
                "Frequently Asked Questions",
                style:
                    appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              verticalSpaceMedium,
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
              ExpandableSection(
                index: 0,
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
              ),
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
              ExpandableSection(
                index: 1,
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
              ),
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
              ExpandableSection(
                index: 2,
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
              ),
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
              ExpandableSection(
                index: 3,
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
              ),
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
                  ExpandableSection(
                    index: 4,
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
                  ),
                  const Divider(
                    color: Color(0xffCACACA),
                    thickness: 1,
                  ),
                  ExpandableSection(
                    index: 5,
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
                  ),
                  verticalSpaceMedium
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountChip(String amount, {bool isSelected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      decoration: BoxDecoration(
        border: Border.all(color: isSelected ?  AppColors.greyColor2 : AppColors.thirdColor),
        borderRadius: BorderRadius.circular(8),
        color: isSelected ? const Color(0xFFF2F2F2) : Colors.white,
      ),
      child: Text(
        amount,
        style: appTextTheme.titleSmall
            ?.copyWith(fontSize: 14, color: Color(0xff6A6A6A)),
      ),
    );
  }
}
