import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/select_location/select_location.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';

@RoutePage()
class LocationBottomSheetPage extends ConsumerStatefulWidget {
  const LocationBottomSheetPage({super.key});
  @override
  ConsumerState<LocationBottomSheetPage> createState() =>
      _LocationBottomSheetPageState();
}

class _LocationBottomSheetPageState
    extends ConsumerState<LocationBottomSheetPage> {
  String? buildingName;
  String? houseFlatFloorNo;
  String? directionsToLocation;
  String? pincode;
  String? area;
  String? coordinates;
  String? addressName;

  void _handleLocationData(
      String? building,
      String? houseFlat,
      String? directions,
      String? pin,
      String? cityArea,
      String? coords,
      String? saveAs) {
    setState(() {
      buildingName = building;
      houseFlatFloorNo = houseFlat;
      directionsToLocation = directions;
      pincode = pin;
      area = cityArea;
      coordinates = coords;
      addressName = saveAs;
    });
  }

  // Future<void> saveAddress() async {
  //   ref.read(isLoadingProvider.notifier).state = true;
  //   final AddressModel addressModel = AddressModel(
  //     id:  const Uuid().v4(),
  //     createdAt: ,
  //     updatedAt: ,
  //     userId: ,
  //     area: ,
  //     buildingName: ,
  //      coordinates: ,
  //     pincode: pincode ?? '',
  //     directionsToLocation: ,
  //     houseFlatFloorNo: ,
  //   );
  //   final addressRes =
  //       await ref.read(userRepositoryProvider).addAddress(addressModel);
  //   addressRes.fold((failToAddAddress) {
  //     ref.read(isLoadingProvider.notifier).state = false;
  //     Fluttertoast.showToast(
  //         msg: failToAddAddress.message ?? 'Something went wrong');
  //   }, (addressAddes) {
  //     ref.read(isLoadingProvider.notifier).state = false;
  //     Fluttertoast.showToast(msg: 'Address added successfully');
  //     context.router.replaceAll([
  //       const HomeRoute(),
  //     ]);
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    final sharedPrefs = ref.watch(prefsProvider);
    final isLoading = ref.watch(isLoadingProvider);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.buttonTextColor,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    verticalSpaceRegular,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text('Confirm location',
                          style: appTextTheme.titleMedium),
                    ),
                    verticalSpaceRegular,
                    LocationSelectionWidget(
                      onLocationSelected: _handleLocationData,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () async {
                                ref.read(isLoadingProvider.notifier).state =
                                    true;
                                // saveAddress();
                                // Implement actual save functionality here
                                print('Building: $buildingName');
                                print('House/Flat: $houseFlatFloorNo');
                                print('Directions: $directionsToLocation');
                                print('Pincode: $pincode');
                                print('Area: $area');
                                print('Coordinates: $coordinates');

                                final addressModel = AddressModel(
                                  createdAt: DateTime.now(),
                                  updatedAt: DateTime.now(),
                                  userId:
                                      sharedPrefs.getString(PrefKeys.userId),
                                  area: area,
                                  buildingName: buildingName,
                                  houseFlatFloorNo: houseFlatFloorNo,
                                  directionsToLocation: directionsToLocation,
                                  pincode: pincode,
                                  coordinates: coordinates,
                                  addressName: addressName,
                                );
                                final addressRes = await ref
                                    .read(profileRepositoryProvider)
                                    .saveAddress(addressModel);
                                ref.read(isLoadingProvider.notifier).state =
                                    false;
                                context.router.replaceAll(
                                    [BottomNavBarRoute(currentIndex: 0)]);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ))
                            : Text(
                                'Confirm',
                                style: appTextTheme.bodyMedium,
                              ),
                      ),
                    ),
                    verticalSpaceRegular, // Add some spacing at the bottom
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
