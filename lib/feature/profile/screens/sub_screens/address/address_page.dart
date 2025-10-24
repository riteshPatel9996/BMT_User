import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/_address_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/add_new_address_sheet.dart';
import '../../../provider/fetch_address_provider.dart';
import '../../../widgets/wallet_card_section_widget.dart';

@RoutePage()
class AddressPage extends ConsumerStatefulWidget {
  const AddressPage({super.key});

  @override
  ConsumerState<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends ConsumerState<AddressPage> {
  @override
  Widget build(BuildContext context) {
    final addresses = ref.watch(addressProvider);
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
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: const Icon(Icons.arrow_back_ios_new_rounded,size: 16,color: AppColors.secondary,),
                          ),
                          horizontalSpaceTiny,
                          Text(
                            "Addresses",
                            style: appTextTheme.titleSmall,
                          ),
                        ],
                      ),
                      verticalSpaceRegular,
                      const WalletCardSectionWidget(showRow: false,),
                      verticalSpaceMedium,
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
                                      AddNewAddressSheet.show(context, addressToEdit: address);
                                    },
                                    child: AddressCardWidget(
                                      initial: address.addressName?[0].toUpperCase() ?? 'A',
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
                                  verticalSpaceSmall,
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
                    ],
                  ),
                ),
              ),
            ),
            AppUtils.ContainerActionButton(
              text: "Add new address",
              context: context,
              onPressed: () {
                AddNewAddressSheet.show(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
