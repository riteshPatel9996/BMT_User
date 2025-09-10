import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../widgets/wallet_card.dart';

class WalletScreenWidgets extends StatelessWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  const WalletScreenWidgets({
    super.key,
    this.onWalletTap,
    this.onReferEarnTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      children: [
        isMobile
            ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            context.router.push(const BmtClubRoute());
                          },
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
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: onWalletTap,
                          child: WalletCard(
                            startColor: const Color(0xffFFBB00),
                            endColor: const Color(0xffFF9800),
                            title: "Your wallet balance",
                            subtitle: "₹0",
                            action: "Add money",
                            icon: Icons.chevron_right,
                            isTrue: false,
                            isPrice: false,
                            isTitle: false,
                          ),
                        ),
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  Row(
                    children: [
                      InkWell(
                        onTap: onReferEarnTap,
                        child: Expanded(
                          child: WalletCard(
                            startColor: const Color(0xffF2F2F2),
                            endColor: const Color(0xffF2F2F2),
                            title: "Earned via referrals",
                            subtitle: "₹0",
                            action: "Start earning",
                            icon: Icons.chevron_right,
                            isTrue: false,
                            isTitle: true,
                            isPrice: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: WalletCard(
                          startColor: const Color(0xffDFC9E4),
                          endColor: const Color(0xffDFC9E4),
                          title: "Curated deals just for you",
                          action: "Feel lucky today",
                          icon: Icons.chevron_right,
                          isTrue: false,
                          isTitle: true,
                          isPrice: false,
                        ),
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        context.router.push(const BmtClubRoute());
                      },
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
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: onWalletTap,
                      child: WalletCard(
                        startColor: const Color(0xffFFBB00),
                        endColor: const Color(0xffFF9800),
                        title: "Your wallet balance",
                        subtitle: "₹0",
                        action: "Add money",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isPrice: false,
                        isTitle: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: InkWell(
                      onTap: onReferEarnTap,
                      child: WalletCard(
                        startColor: const Color(0xffF2F2F2),
                        endColor: const Color(0xffF2F2F2),
                        title: "Earned via referrals",
                        subtitle: "₹0",
                        action: "Start earning",
                        icon: Icons.chevron_right,
                        isTrue: false,
                        isTitle: true,
                        isPrice: false,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: WalletCard(
                      startColor: const Color(0xffDFC9E4),
                      endColor: const Color(0xffDFC9E4),
                      title: "Curated deals just for you",
                      action: "Feel lucky today",
                      icon: Icons.chevron_right,
                      isTrue: false,
                      isTitle: true,
                      isPrice: false,
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}
