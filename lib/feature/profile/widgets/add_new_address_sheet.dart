import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../core/widgets/select_location/select_location.dart';
import '../provider/fetch_address_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddNewAddressSheet extends ConsumerStatefulWidget {
  final AddressModel? addressToEdit;

  const AddNewAddressSheet({
    super.key,
    this.addressToEdit,
  });

  static void show(BuildContext context, {AddressModel? addressToEdit}) {
    final isGreaterThanTablet =
        ResponsiveBreakpoints.of(context).largerThan(TABLET);

    if (isGreaterThanTablet) {
      AppUtils.showCustomDialog(
        context: context,
        isDismissible: true,
        maxHeight: 700,
        child: AddNewAddressSheet(addressToEdit: addressToEdit),
      );
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.93,
      ),
      builder: (context) => AddNewAddressSheet(addressToEdit: addressToEdit),
    );
  }

  @override
  ConsumerState<AddNewAddressSheet> createState() => _AddNewAddressSheetState();
}

class _AddNewAddressSheetState extends ConsumerState<AddNewAddressSheet> {
  String? buildingName;
  String? houseFlatFloorNo;
  String? directionsToLocation;
  String? pincode;
  String? area;
  String? coordinates;
  String? addressName;
  final ValueNotifier<bool> _isEditLoader = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isDeleteLoader = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);
  final _formKey = GlobalKey<FormState>();
  bool get isEditMode => widget.addressToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      // Pre-fill the form with existing address data
      final address = widget.addressToEdit!;
      buildingName = address.buildingName;
      houseFlatFloorNo = address.houseFlatFloorNo;
      directionsToLocation = address.directionsToLocation;
      pincode = address.pincode;
      area = address.area;
      coordinates = address.coordinates;
      addressName = address.addressName;
    }
  }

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

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (isEditMode) {
      _isEditLoader.value = true;
    } else {
      _isLoading.value = true;
    }
    try {
      final userId = ref.read(prefsProvider).getString(PrefKeys.userId);

      final address = AddressModel(
        id: isEditMode ? widget.addressToEdit!.id : null,
        userId: userId,
        addressName: addressName,
        buildingName: buildingName,
        houseFlatFloorNo: houseFlatFloorNo,
        directionsToLocation: directionsToLocation,
        pincode: pincode,
        area: area,
        coordinates: coordinates,
        createdAt:
            isEditMode ? widget.addressToEdit!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      print("Saving address with data: ${address.toMap()}");

      if (isEditMode) {
        await ref.read(profileRepositoryProvider).updateAddress(address);
        if (mounted) {
          ref.invalidate(addressProvider);
          Navigator.pop(context);
          Fluttertoast.showToast(
            msg: 'Address updated successfully',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
          );
        }
      } else {
        await ref.read(profileRepositoryProvider).saveAddress(address);
        if (mounted) {
          ref.invalidate(addressProvider);
          Navigator.pop(context);
          Fluttertoast.showToast(
            msg: 'Address saved successfully',
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg:
              'Error ${isEditMode ? 'updating' : 'saving'} address: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.CENTER,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } finally {
      if (isEditMode) {
        _isEditLoader.value = false;
      } else {
        _isLoading.value = false;
      }
    }
  }

  Future<void> _deleteAddress() async {
    if (!isEditMode) return;

    _isDeleteLoader.value = true;
    try {
      final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
      await ref
          .read(profileRepositoryProvider)
          .deleteAddress(userId!, widget.addressToEdit!.id.toString());
      if (mounted) {
        ref.invalidate(addressProvider);
        Navigator.pop(context);
        Fluttertoast.showToast(
          msg: 'Address deleted successfully',
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.CENTER,
        );
      }
    } catch (e) {
      if (mounted) {
        Fluttertoast.showToast(
          msg: 'Error deleting address: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.CENTER,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } finally {
      _isDeleteLoader.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGreaterThanTablet =
        ResponsiveBreakpoints.of(context).largerThan(TABLET);
    return Padding(
      padding: EdgeInsets.only(
        bottom:
            isGreaterThanTablet ? 0 : MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: isGreaterThanTablet
            ? null
            : MediaQuery.of(context).size.height * 0.85,
        width: isGreaterThanTablet ? 800 : null,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isGreaterThanTablet) ...[
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
            Padding(
              padding: EdgeInsets.all(isGreaterThanTablet ? 8 : 16.0),
              child: Text(
                isEditMode
                    ? widget.addressToEdit!.addressName!
                    : 'Add new address',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 24 : 24.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            LocationSelectionWidget(
              onLocationSelected: _handleLocationData,
              formKey: _formKey,
              initialAddressData: isEditMode ? widget.addressToEdit : null,
            ),
            // Buttons for Add or Edit/Delete
            Padding(
              padding: EdgeInsets.all(isGreaterThanTablet ? 8 : 16.0),
              child: isEditMode
                  ? Row(
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                              valueListenable: _isDeleteLoader,
                              builder: (context, isLoading, child) {
                                return ElevatedButton(
                                  onPressed: isLoading ? null : _deleteAddress,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: const BorderSide(color: Colors.red),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.red),
                                          ),
                                        )
                                      : Text(
                                          'Delete',
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            color: Colors.red,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                );
                              }),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                              valueListenable: _isEditLoader,
                              builder: (context, isLoading, child) {
                                return ElevatedButton(
                                  onPressed: isLoading ? null : _saveAddress,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF61007D),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Confirm',
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                );
                              }),
                        ),
                      ],
                    )
                  : ValueListenableBuilder<bool>(
                      valueListenable: _isLoading,
                      builder: (context, isLoading, child) {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _saveAddress,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF61007D),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Text(
                                    'Add',
                                    style: appTextTheme.titleSmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _isEditLoader.dispose();
    _isDeleteLoader.dispose();
    _isLoading.dispose();
    super.dispose();
  }
}
