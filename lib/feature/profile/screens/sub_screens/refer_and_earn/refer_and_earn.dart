import 'package:auto_route/auto_route.dart';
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
import '../../../widgets/wallet_card_section_widget.dart';


@RoutePage()
class ReferAndEarnPage extends StatefulWidget {
  const ReferAndEarnPage({super.key});

  @override
  State<ReferAndEarnPage> createState() => _ReferAndEarnState();
}

class _ReferAndEarnState extends State<ReferAndEarnPage> {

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
                const WalletCardSectionWidget(showRow: false,),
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
