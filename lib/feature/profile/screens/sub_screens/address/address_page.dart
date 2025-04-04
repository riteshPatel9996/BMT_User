import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/widgets/google_map.dart';
import '../../../widgets/add_new_address_sheet.dart';
import '../../../widgets/wallet_card.dart';

class AddressPage extends StatefulWidget {
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: SymmetricPadding(
                  vertical: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(Icons.arrow_back_ios_new_rounded),
                          ),
                          Text(
                            "Addresses",
                            style: appTextTheme.titleSmall,
                          ),
                        ],
                      ),
                      verticalSpaceRegular,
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
                      const _AddressCard(
                        initial: 'B',
                        title: 'Bandra home',
                        address:
                            'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
                      ),
                      verticalSpaceSmall,
                      const _AddressCard(
                        initial: 'M',
                        title: "Mom's",
                        address:
                            'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
                      ),
                      verticalSpaceSmall,
                      const _AddressCard(
                        initial: 'O',
                        title: 'Office',
                        address:
                            'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AppUtils.ContainerActionButton(text: "Add new address", context: context,
            onPressed: (){
              AddNewAddressSheet.show(context);
            })
            // Add new address button
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final String initial;
  final String title;
  final String address;

  const _AddressCard({
    required this.initial,
    required this.title,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xffCACACA)),
        borderRadius: BorderRadius.circular(8),
      ),
      child:Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0XFFf2f2f2),
                child: Text(
                  initial,
                  style: appTextTheme.bodyMedium?.copyWith(color: const Color(0xffCACACA))
                ),
              ),
              horizontalSpaceSmall,
              Text(
                title,
                  style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary)
              ),
              const Spacer(),
              const Icon(Icons.chevron_right),
            ],
          ),
          verticalSpaceRegular,
          Text(
            address,
              style: appTextTheme.headlineSmall?.copyWith(color: const Color(0xff6A6A6A))
          ),
        ],
      )
    );
  }
}
