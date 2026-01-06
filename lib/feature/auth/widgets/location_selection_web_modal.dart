import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/select_location/select_location.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LocationSelectionWebModal extends ConsumerStatefulWidget {
  const LocationSelectionWebModal({super.key});

  @override
  ConsumerState<LocationSelectionWebModal> createState() =>
      _LocationSelectionWebModalState();
}

class _LocationSelectionWebModalState
    extends ConsumerState<LocationSelectionWebModal> {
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

  Future<void> _handleConfirm() async {
    ref.read(isLoadingProvider.notifier).state = true;
    final sharedPrefs = ref.watch(prefsProvider);
    
    final addressModel = AddressModel(
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      userId: sharedPrefs.getString(PrefKeys.userId),
      area: area,
      buildingName: buildingName,
      houseFlatFloorNo: houseFlatFloorNo,
      directionsToLocation: directionsToLocation,
      pincode: pincode,
      coordinates: coordinates,
      addressName: addressName,
    );
    
    try {
      await ref.read(profileRepositoryProvider).saveAddress(addressModel);
      ref.read(isLoadingProvider.notifier).state = false;
      if (mounted) {
        Navigator.of(context).pop();
        if (kIsWeb) {
          // Navigate to HomeRoute on web (same as login flow)
          context.router.replace(const HomeRoute());
        } else {
          context.router.replaceAll([BottomNavBarRoute(currentIndex: 0)]);
        }
      }
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      // Handle error
    }
  }

  Future<void> _handleSetupLater() async {
    if (mounted) {
      Navigator.of(context).pop();
      if (kIsWeb) {
        // Navigate to HomeRoute on web (same as login flow)
        context.router.replace(const HomeRoute());
      } else {
        context.router.replaceAll([BottomNavBarRoute(currentIndex: 0)]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(isLoadingProvider);
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.85; // Use 85% of screen height

    return CommonWebModalSheet(
      child: SizedBox(
        width: 600,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              // Header
              Text(
                'Almost there...\nTell us where to send\nour taskman',
                style: appTextTheme.displayMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              verticalSpaceMedium,
              // Location selection widget - needs bounded height for Expanded widget inside
              // LocationSelectionWidget already includes the map, so we don't need the placeholder
              SizedBox(
                height: 500, // Fixed height for LocationSelectionWidget (includes map)
                child: LocationSelectionWidget(
                  onLocationSelected: _handleLocationData,
                ),
              ),
                verticalSpaceRegular,
                // Buttons
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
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
                            style: appTextTheme.displayMedium?.copyWith(
                              color: AppColors.buttonTextColor,
                            ),
                          ),
                  ),
                ),
                verticalSpaceSmall,
                TextButton(
                  onPressed: isLoading ? null : _handleSetupLater,
                  child: Text(
                    'Setup later',
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

