import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../core/constants/paths.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class BmtWalletWeb extends StatefulWidget {
   BmtWalletWeb({required this.maxWidth,super.key});
  final double maxWidth;

  @override
  State<BmtWalletWeb> createState() => _BmtWalletWebState();
}

class _BmtWalletWebState extends State<BmtWalletWeb> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WalletScreenWidgets(maxWidth: widget.maxWidth),
        verticalSpaceRegular,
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
                                "₹ 2000",
                                style: appTextTheme.titleLarge?.copyWith(
                                    fontSize: 48, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 32,
            ),
            Expanded(
              child: Container(
                width: 450,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
        color: AppColors.primary,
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
          ],
        ),


      ],
    );

  }
}
