import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../widgets/rating_modal_sheet.dart';
import '../../../widgets/sub_widgets/refer_and_earn_mobile_body_widget.dart';
import '../../../widgets/wallet_card.dart';

class ReferAndEarn extends StatefulWidget {
  const ReferAndEarn({super.key});

  @override
  State<ReferAndEarn> createState() => _ReferAndEarnState();
}

class _ReferAndEarnState extends State<ReferAndEarn> {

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
                const ReferAndEarnMobileBody()
              ],
            ),
          ),
        ),
      ),
    );
  }
}
