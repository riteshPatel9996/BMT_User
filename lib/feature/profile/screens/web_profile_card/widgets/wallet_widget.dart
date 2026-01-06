import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/bmt_club/provider/user_details_provider.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../widgets/wallet_card.dart';

class WalletScreenWidgets extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;

  const WalletScreenWidgets({
    super.key,
    this.onWalletTap,
    this.onReferEarnTap,
  });

  @override
  ConsumerState<WalletScreenWidgets> createState() =>
      _WalletScreenWidgetsState();
}

class _WalletScreenWidgetsState extends ConsumerState<WalletScreenWidgets> {
  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final walletBalanceAsync = ref.watch(walletBalanceProvider);
    final userDetailsAsync = ref.watch(userDetailsProvider);
    return Column(
      children: [
        isMobile
            ? Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: userDetailsAsync.when(
                          data: (userDetails) => WalletCard(
                              onPressed: () {
                                context.router.push(const BmtClubRoute());
                              },
                              startColor: const Color(0xff61007D),
                              endColor: const Color(0xffB000E3),
                              subtitle:
                                  "Savings ₹${userDetails?.totalClubMembershipSavings?.toString() ?? '0'}",
                              action: "Explore benefits",
                              icon: Icons.chevron_right,
                              isTrue: true,
                              isPrice: false,
                              isTitle: false),
                          loading: () => WalletCard(
                              onPressed: () {
                                context.router.push(const BmtClubRoute());
                              },
                              startColor: const Color(0xff61007D),
                              endColor: const Color(0xffB000E3),
                              subtitle: "Savings Loading...",
                              action: "Explore benefits",
                              icon: Icons.chevron_right,
                              isTrue: true,
                              isPrice: false,
                              isTitle: false),
                          error: (error, stackTrace) => WalletCard(
                              onPressed: () {
                                context.router.push(const BmtClubRoute());
                              },
                              startColor: const Color(0xff61007D),
                              endColor: const Color(0xffB000E3),
                              subtitle: "Savings ₹0",
                              action: "Explore benefits",
                              icon: Icons.chevron_right,
                              isTrue: true,
                              isPrice: false,
                              isTitle: false),
                        ),
                      ),
                      horizontalSpaceSmall,
                      Expanded(
                        child: walletBalanceAsync.when(
                          data: (wallet) => WalletCard(
                              onPressed: () {
                                context.router.push(const BmtWalletRoute());
                              },
                              startColor: const Color(0xffFFBB00),
                              endColor: const Color(0xffFF9800),
                              title: "Your wallet balance",
                              subtitle:
                                  "₹${wallet.balance?.toStringAsFixed(0) ?? '0'}",
                              action: "Add money",
                              icon: Icons.chevron_right,
                              isTrue: false,
                              isPrice: false,
                              isTitle: false),
                          loading: () => WalletCard(
                              startColor: const Color(0xffFFBB00),
                              endColor: const Color(0xffFF9800),
                              title: "Your wallet balance",
                              subtitle: "Loading...",
                              action: "Add money",
                              icon: Icons.chevron_right,
                              isTrue: false,
                              isPrice: false,
                              isTitle: false),
                          error: (error, stackTrace) => WalletCard(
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
                      ),
                    ],
                  ),
                  verticalSpaceRegular,
                  Row(
                    children: [
                      InkWell(
                        onTap: widget.onReferEarnTap,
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
                      child: userDetailsAsync.when(
                        data: (userDetails) => WalletCard(
                            onPressed: () {
                              context.router.push(const BmtClubRoute());
                            },
                            startColor: const Color(0xff61007D),
                            endColor: const Color(0xffB000E3),
                            subtitle:
                                "Savings ₹${userDetails?.totalClubMembershipSavings?.toString() ?? '0'}",
                            action: "Explore benefits",
                            icon: Icons.chevron_right,
                            isTrue: true,
                            isPrice: false,
                            isTitle: false),
                        loading: () => WalletCard(
                            onPressed: () {
                              context.router.push(const BmtClubRoute());
                            },
                            startColor: const Color(0xff61007D),
                            endColor: const Color(0xffB000E3),
                            subtitle: "Savings Loading...",
                            action: "Explore benefits",
                            icon: Icons.chevron_right,
                            isTrue: true,
                            isPrice: false,
                            isTitle: false),
                        error: (error, stackTrace) => WalletCard(
                            onPressed: () {
                              context.router.push(const BmtClubRoute());
                            },
                            startColor: const Color(0xff61007D),
                            endColor: const Color(0xffB000E3),
                            subtitle: "Savings ₹0",
                            action: "Explore benefits",
                            icon: Icons.chevron_right,
                            isTrue: true,
                            isPrice: false,
                            isTitle: false),
                      ),
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: InkWell(
                      onTap: widget.onWalletTap,
                      child: walletBalanceAsync.when(
                        data: (wallet) => WalletCard(
                            onPressed: widget.onWalletTap,
                            startColor: const Color(0xffFFBB00),
                            endColor: const Color(0xffFF9800),
                            title: "Your wallet balance",
                            subtitle:
                                "₹${wallet.balance?.toStringAsFixed(0) ?? '0'}",
                            action: "Add money",
                            icon: Icons.chevron_right,
                            isTrue: false,
                            isPrice: false,
                            isTitle: false),
                        loading: () => WalletCard(
                            onPressed: widget.onWalletTap,
                            startColor: const Color(0xffFFBB00),
                            endColor: const Color(0xffFF9800),
                            title: "Your wallet balance",
                            subtitle: "Loading...",
                            action: "Add money",
                            icon: Icons.chevron_right,
                            isTrue: false,
                            isPrice: false,
                            isTitle: false),
                        error: (error, stackTrace) => WalletCard(
                            onPressed: widget.onWalletTap,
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
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: InkWell(
                      onTap: widget.onReferEarnTap,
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
                  horizontalSpaceSmall,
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
