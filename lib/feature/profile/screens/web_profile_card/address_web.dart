import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/address_card_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/address_modal_widget.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/wallet_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class AddressPageWeb extends ConsumerStatefulWidget {
  const AddressPageWeb({ super.key});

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
        isMobile  || isTablet ? verticalSpaceRegular : const SizedBox.shrink(),
        const WalletScreenWidgets(),
        verticalSpaceRegular,
        Align(
          alignment: Alignment.topRight,
          child: ElevatedButton(
            onPressed: () {
              AddressModalWidget.show(
                context,
                title: 'Add new address',
                onConfirm: (addressData) {
                  // Handle address creation
                  debugPrint('New address data: $addressData');
                },
              );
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
                        AddressModalWidget.show(
                          context,
                          title: address.addressName ?? 'Address',
                          onConfirm: (addressData) {
                            // Handle address update
                            debugPrint('Updated address data: $addressData');
                          },
                          onDelete: () {
                            // Handle address deletion
                            debugPrint('Deleting address: ${address.id}');
                          },
                        );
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
