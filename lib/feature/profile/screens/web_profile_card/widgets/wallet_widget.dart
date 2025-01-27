import 'package:flutter/material.dart';

import '../../../../bmt_club/screens/bmt_club_page.dart';
import '../../../widgets/wallet_card.dart';

class WalletScreenWidgets extends StatelessWidget {
  final double maxWidth;

  const WalletScreenWidgets({Key? key, required this.maxWidth}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = maxWidth < 768;

    return Column(
      children: [
        if (isSmallScreen)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: ElevatedButton(
              onPressed: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.menu),
                  SizedBox(width: 8),
                  Text('Menu'),
                ],
              ),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: (){
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> BmtClubPage()));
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
            const SizedBox(width: 16),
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
