import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/address_card_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:bookmytask/feature/profile/widgets/add_new_address_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class AddressPageWeb extends ConsumerStatefulWidget {
  final VoidCallback? onWalletTap;
  final VoidCallback? onReferEarnTap;
  
  const AddressPageWeb({super.key, this.onWalletTap, this.onReferEarnTap});

  @override
  ConsumerState<AddressPageWeb> createState() => _AddressPageWebState();
}

class _AddressPageWebState extends ConsumerState<AddressPageWeb> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final addresses = ref.watch(addressProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        isMobile || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        WalletScreenWidgets(
          onWalletTap: widget.onWalletTap,
          onReferEarnTap: widget.onReferEarnTap,
        ),
        verticalSpaceRegular,
        Align(
          alignment: Alignment.topRight,
          child: ElevatedButton(
            onPressed: () {
              AddNewAddressSheet.show(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff61007D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            child: Text(
              'Add new address',
              style: appTextTheme.labelMedium?.copyWith(color: Colors.white),
            ),
          ),
        ),
        verticalSpaceRegular,
        addresses.when(
          data: (addresses) {
            if (addresses.isEmpty) {
              return Column(
                children: [
                  verticalSpaceRegular,
                  Center(
                    child: Text(
                      'No addresses saved yet',
                      style: appTextTheme.titleSmall,
                    ),
                  ),
                ],
              );
            }
            return Column(
              children: addresses.map((address) {
                return Column(
                  children: [
                    InkWell(
                      onTap: () {
                        AddNewAddressSheet.show(context,
                            addressToEdit: address);
                      },
                      child: AddressCard(
                        initial: address.addressName?[0] ?? 'A',
                        title: address.addressName ?? 'Address',
                        address: [
                          address.buildingName,
                          address.houseFlatFloorNo,
                          address.directionsToLocation,
                          address.area,
                          address.pincode,
                        ].where((e) => e != null).join(', '),
                      ),
                    ),
                    verticalSpaceRegular,
                  ],
                );
              }).toList(),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => Center(
            child: Text(
              'Error loading addresses: $error',
              style: appTextTheme.bodyLarge?.copyWith(
                color: Colors.red,
              ),
            ),
          ),
        ),
        verticalSpaceLarge100,
      ],
    );
  }
}
