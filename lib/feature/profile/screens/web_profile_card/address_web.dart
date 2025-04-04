import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/address_card_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/app_utiles.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/google_map.dart';

class AddressPageWeb extends StatefulWidget {
  const AddressPageWeb({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<AddressPageWeb> createState() => _AddressPageWebState();
}

class _AddressPageWebState extends State<AddressPageWeb> {
  void _showAddressModal(String title) {
    AppUtils.showCustomDialog(
      context: context,
      maxHeight: 700,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: appTextTheme.titleMedium),
          verticalSpaceRegular,
          // Search Bar
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Soona Mahal, 143, Marine Dr, Churchgate, Mumbai, Maharashtra 400020',
                hintStyle: appTextTheme.labelMedium?.copyWith(
                  color: AppColors.secondary,
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                suffixIcon: const Icon(Icons.edit, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          verticalSpaceRegular,
          // Use current location
          InkWell(
            onTap: () {},
            child: Text(
              'Use my current location',
              style: appTextTheme.titleSmall
            ),
          ),
          verticalSpaceRegular,
          // Map
          const SizedBox(
            height: 200,
            child: GoogleMapPickerWidget(
              showLocationButton: true,
              showMapTypeButton: false,
            ),
          ),
          verticalSpaceRegular,
          // Saved addresses
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:  Text('Winston house',style:appTextTheme.labelMedium?.copyWith(color: AppColors.secondary) ,),
                ),
              ),
              horizontalSpaceRegular,
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:  Text('Bandra home',style:appTextTheme.labelMedium?.copyWith(color: AppColors.secondary)),
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          // Address input
          TextField(
            decoration: InputDecoration(
              hintStyle:appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
              hintText: 'A203, near St Anthony Church, Pali Mala, Bandra West,',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          verticalSpaceRegular,
          // Optional directions
          TextField(
            decoration: InputDecoration(
              hintStyle:appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
              hintText: 'Directions to reach (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          verticalSpaceRegular,
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:  Text('Delete',style: appTextTheme.displayMedium?.copyWith(color:const Color(0xffD70015)),),
                ),
              ),
              horizontalSpaceRegular,
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child:  Text('Confirm',style:  appTextTheme.displayMedium?.copyWith(color:Colors.white,),
                ),
              )),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WalletScreenWidgets(maxWidth: widget.maxWidth),
        verticalSpaceRegular,
        InkWell(
          onTap: () => _showAddressModal('Bandra home'),
          child: const AddressCard(
            initial: 'B',
            title: 'Bandra home',
            address:
                'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
          ),
        ),
        verticalSpaceRegular,
        InkWell(
          onTap: () => _showAddressModal("Mom's"),
          child: const AddressCard(
            initial: 'M',
            title: "Mom's",
            address:
                'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
          ),
        ),
        verticalSpaceRegular,
        InkWell(
          onTap: () => _showAddressModal('Office'),
          child: const AddressCard(
            initial: 'O',
            title: 'Office',
            address:
                'Winston house. A203, near St Anthony Church, Pali Mala, Bandra West, Mumbai 203303',
          ),
        ),
        verticalSpaceLarge100,
      ],
    );
  }
}

