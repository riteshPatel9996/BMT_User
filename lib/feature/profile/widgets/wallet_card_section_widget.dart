import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/fetch_wallet_balance_provider.dart';
import 'package:bookmytask/feature/profile/widgets/wallet_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WalletCardSectionWidget extends ConsumerWidget {
  final bool showRow;

  const WalletCardSectionWidget({
    super.key,
    this.showRow = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletBalanceAsync = ref.watch(walletBalanceProvider);

    return Column(
      children: [
          Row(
            children: [
              Expanded(
                child: WalletCard(
                    onPressed: () {
                      context.router.push(const BmtClubRoute());
                    },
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
                child: walletBalanceAsync.when(
                  data: (wallet) => WalletCard(
                      startColor: const Color(0xffFFBB00),
                      endColor: const Color(0xffFF9800),
                      title: "Your wallet balance",
                      subtitle: "₹${wallet.balance?.toStringAsFixed(0) ?? '0'}",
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
          verticalSpaceSmall,
        if (showRow)
          Row(
            children: [
              Expanded(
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
                    isPrice: true),
              ),
            ],
          ),
      ],
    );
  }
}
