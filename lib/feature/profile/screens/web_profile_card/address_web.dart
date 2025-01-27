import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/address_card_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';

import '../../../../core/utility/design_utility.dart';

class AddressPageWeb extends StatelessWidget {
   AddressPageWeb({required this.maxWidth,super.key});
  final double maxWidth;


  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WalletScreenWidgets(maxWidth: maxWidth),
        verticalSpaceRegular,
        const AddressCard(
          initial: 'B',
          title: 'Bandra home',
          address:
          'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
        ),
        verticalSpaceRegular,
        const AddressCard(
          initial: 'M',
          title: "Mom's",
          address:
          'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
        ),
        verticalSpaceRegular,
        const AddressCard(
          initial: 'O',
          title: 'Office',
          address:
          'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
        ),
        verticalSpaceLarge100
      ],
    );
  }
}

