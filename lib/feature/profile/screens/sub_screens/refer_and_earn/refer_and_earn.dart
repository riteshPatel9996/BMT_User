import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/rating_modal_sheet.dart';
import '../../../widgets/wallet_card.dart';

class ReferAndEarn extends StatefulWidget {
  const ReferAndEarn({super.key});

  @override
  State<ReferAndEarn> createState() => _ReferAndEarnState();
}

class _ReferAndEarnState extends State<ReferAndEarn> {
  int? expandedIndex;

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
                      child: const Icon(Icons.arrow_back_ios_new_rounded,size: 16,color: AppColors.secondary,),
                    ),
                    horizontalSpaceTiny,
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
                        isTitle: false,
                      ),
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
                InkWell(
                  onTap: () {
                    RatingModalSheet.referAndEarn(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xffCACACA))),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          SvgPicture.asset(
                            SvgPaths.partner,
                            color: Color(0xffCACACA),
                          ),
                          horizontalSpaceSmall,
                          Text(
                            "+91",
                            style: appTextTheme.titleSmall
                                ?.copyWith(color: const Color(0xffCACACA)),
                          ),
                          horizontalSpaceSmall,
                          Text("Enter your friend's phone number",
                              style: appTextTheme.titleSmall
                                  ?.copyWith(color: AppColors.secondary)),
                        ],
                      ),
                    ),
                  ),
                ),
                // TextField(
                //   decoration: InputDecoration(
                //     prefixIcon: Container(
                //       padding: const EdgeInsets.symmetric(horizontal: 12),
                //       child: Row(
                //         mainAxisSize: MainAxisSize.min,
                //         children: [
                //           SvgPicture.asset(
                //             SvgPaths.partner,
                //             color: Color(0xffCACACA),
                //           ),
                //           const SizedBox(width: 8),
                //           Text(
                //             "+91",
                //             style: appTextTheme.titleSmall
                //                 ?.copyWith(color: const Color(0xffCACACA)),
                //           ),
                //         ],
                //       ),
                //     ),
                //     hintText: "Enter your friend's phone number",
                //     hintStyle: appTextTheme.titleSmall?.copyWith(
                //       color: const Color(0xff6A6A6A),
                //     ),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(8),
                //       borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                //     ),
                //   ),
                // ),
                verticalSpaceMedium,
                Text(
                  "It's like free money!",
                  style: appTextTheme.titleMedium,
                ),
                verticalSpaceMedium,
                _buildBenefitRow(
                  "Earn ₹50 cashback when a friend orders with your code!",
                ),
                verticalSpaceTiny,
                Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 15.0),
                      child: Text(
                        "|",
                        style:
                            TextStyle(fontSize: 20, color: Color(0xffFF9800)),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .8,
                      child: const Divider(
                        color: AppColors.greyColor2,
                        thickness: 1,
                        height: 0,
                      ),
                    ),
                  ],
                ),
                verticalSpaceTiny,
                _buildBenefitRow(
                  "They get ₹100 off + a free DIY kit on their first order",
                ),
                verticalSpaceTiny,
                Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 15.0),
                      child: Text(
                        "|",
                        style:
                            TextStyle(fontSize: 20, color: Color(0xffFF9800)),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .8,
                      child: const Divider(
                        height: 0,
                        color: AppColors.greyColor2,
                        thickness: 1,
                      ),
                    ),
                  ],
                ),
                verticalSpaceTiny,
                _buildBenefitRow(
                  "Bag upto ₹2500 on your first 25 successful referrals!",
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
                  child: Column(
                    children: [
                      Row(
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
                                style: appTextTheme.titleLarge?.copyWith(
                                    fontSize: 48, color: Colors.white),
                              ),
                            ],
                          ),
                        ],
                      ),
                      verticalSpaceRegular,
                      const Divider(
                        color: Colors.white,
                        thickness: 1,
                        height: 0,
                      ),
                      verticalSpaceSmall,
                      Text(
                        "Cash in every time you bring a buddy to our task master tribe. Use your earnings for any service booking!",
                        style: appTextTheme.bodySmall
                            ?.copyWith(color: Colors.white),
                      )
                    ],
                  ),
                ),
                verticalSpaceMedium,
                Text(
                  "Frequently Asked Questions",
                  style: appTextTheme.bodyMedium
                      ?.copyWith(color: AppColors.primary),
                ),
                verticalSpaceMedium,
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  0,
                ),
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  1,
                ),
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  2,
                ),
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  3,
                ),
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  4,
                ),
                _buildFAQItem(
                  "Torem ipsum dolor sit amet, consectetur adipiscing elit.",
                  "Dorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, mebcccctus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed",
                  5,
                ),
              ],
            ),
          ),
        ),
      ),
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
              color: Color(0xffFF9800),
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

  Widget _buildFAQItem(String title, String content, int index) {
    bool isExpanded = expandedIndex == index;

    return Column(
      children: [
        const Divider(color: Color(0xffCACACA), thickness: 1),
        InkWell(
          onTap: () {
            setState(() {
              expandedIndex = isExpanded ? null : index;
            });
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: appTextTheme.headlineSmall?.copyWith(
                      color: const Color(0xff6A6A6A),
                    ),
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: const Color(0xff6A6A6A),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              content,
              style: appTextTheme.headlineSmall?.copyWith(
                color: const Color(0xff6A6A6A),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

//sk_hKaiDyFwhoUGjOZ0
