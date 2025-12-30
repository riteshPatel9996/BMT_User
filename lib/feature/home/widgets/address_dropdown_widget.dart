import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/loader.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/profile/widgets/add_new_address_sheet.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:responsive_framework/responsive_framework.dart';

class AddressDropdownWidget extends ConsumerStatefulWidget {
  const AddressDropdownWidget({
    super.key,
  });

  @override
  ConsumerState<AddressDropdownWidget> createState() =>
      _AddressDropdownWidgetState();
}

class _AddressDropdownWidgetState extends ConsumerState<AddressDropdownWidget> {
  String? _currentLocationAddressName;

  @override
  Widget build(BuildContext context) {
    final bookingData = ref.watch(bookingProvider);
    final session = ref.watch(supabaseAuthProvider).currentSession;
    final addressesAsync = session != null
        ? ref.watch(addressProvider)
        : const AsyncValue<List<AddressModel>>.data([]);

    return DropdownMenuTheme(
      data: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(Colors.white),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: IntrinsicWidth(
          child: session == null
              ? _buildUnauthenticatedButton()
              : _buildAuthenticatedDropdown(bookingData, addressesAsync),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedDropdown(
    BookingData bookingData,
    AsyncValue<List<AddressModel>> addressesAsync,
  ) {
    final selectedAddressName =
        _getSelectedAddressName(bookingData, addressesAsync);
    return addressesAsync.when(
      data: (addresses) => _buildAddressDropdown(
        addresses,
        bookingData,
        selectedAddressName,
      ),
      loading: () => const SizedBox(
        width: 20,
        height: 20,
        child: CommonLoader(),
      ),
      error: (er, st) => Text(
        er.toString(),
        style: appTextTheme.titleMedium?.copyWith(
          color: const Color(0xff6A6A6A),
          fontSize: 24,
        ),
      ),
    );
  }

  String _getSelectedAddressName(
    BookingData bookingData,
    AsyncValue<List<AddressModel>> addressesAsync,
  ) {
    // If user has selected an address in booking, use that
    if (bookingData.address?.addressName != null &&
        bookingData.address!.addressName!.isNotEmpty) {
      return bookingData.address!.addressName!;
    }
    // Otherwise, get from saved addresses or use current location
    return addressesAsync.when(
      data: (addresses) {
        if (addresses.isNotEmpty &&
            addresses.first.addressName != null &&
            addresses.first.addressName!.isNotEmpty) {
          return addresses.first.addressName!;
        }
        // If no addresses, try to get current location
        if (_currentLocationAddressName == null) {
          _getCurrentLocationAddress();
        }
        return _currentLocationAddressName ?? 'Home';
      },
      loading: () {
        // While loading, try to get current location if not already fetched
        if (_currentLocationAddressName == null) {
          _getCurrentLocationAddress();
        }
        return _currentLocationAddressName ?? 'Home';
      },
      error: (_, __) {
        // On error, try to get current location
        if (_currentLocationAddressName == null) {
          _getCurrentLocationAddress();
        }
        return _currentLocationAddressName ?? 'Home';
      },
    );
  }

  Widget _buildAddressDropdown(
    List<AddressModel> addresses,
    BookingData bookingData,
    String selectedAddressName,
  ) {
    const String addNewAddressValue = '__ADD_NEW_ADDRESS__';

    // Build menu items
    final items = <PopupMenuItem<String>>[
      ...addresses.map((address) => PopupMenuItem<String>(
            value: address.id.toString(),
            child: Text(
              address.addressName ?? 'Address',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.greyColor2,
                fontSize: 24,
              ),
            ),
          )),
      PopupMenuItem<String>(
        value: addNewAddressValue,
        child: _buildAddNewAddressItem(),
      ),
    ];

    // Get selected value and display text
    final selectedValue =
        _getSelectedValue(addresses, bookingData, selectedAddressName);
    final displayText =
        _getDisplayText(addresses, selectedValue, selectedAddressName);

    return PopupMenuButton<String>(
      tooltip: '', // Disable tooltip
      offset: const Offset(0, 10), // Position menu below button
      child: _buildDropdownButton(displayText),
      itemBuilder: (context) => items,
      onSelected: (value) => _handleAddressSelection(
        value,
        addNewAddressValue,
        addresses,
      ),
    );
  }

  Widget _buildDropdownButton(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          text,
          style: appTextTheme.titleMedium?.copyWith(
            color: const Color(0xff6A6A6A),
            fontWeight: FontWeight.w400,
            fontSize: 24,
          ),
        ),
        const SizedBox(width: 4),
        const Icon(
          Icons.keyboard_arrow_down,
          size: 32,
          color: Colors.black54,
        ),
      ],
    );
  }

  Widget _buildAddNewAddressItem() {
    return Row(
      children: [
        const Icon(Icons.add_circle_outline_rounded,
            color: AppColors.primary, size: 20),
        horizontalSpaceSmall,
        Text(
          'Add new address',
          style: appTextTheme.displayMedium?.copyWith(
            color: AppColors.primary,
            fontSize: 24,
          ),
        ),
      ],
    );
  }

  String _getSelectedValue(
    List<AddressModel> addresses,
    BookingData bookingData,
    String selectedAddressName,
  ) {
    const String addNewAddressValue = '__ADD_NEW_ADDRESS__';

    if (addresses.isEmpty) {
      return selectedAddressName.isNotEmpty
          ? selectedAddressName
          : addNewAddressValue;
    }

    if (bookingData.address?.id != null) {
      final selectedId = bookingData.address!.id.toString();
      if (addresses.any((a) => a.id.toString() == selectedId)) {
        return selectedId;
      }
    }
    return addresses.first.id.toString();
  }

  String _getDisplayText(
    List<AddressModel> addresses,
    String selectedValue,
    String selectedAddressName,
  ) {
    if (addresses.isEmpty) return selectedAddressName;

    try {
      final selectedAddress = addresses.firstWhere(
        (address) => address.id.toString() == selectedValue,
      );
      return selectedAddress.addressName ?? 'Home';
    } catch (e) {
      return addresses.first.addressName ?? 'Home';
    }
  }

  void _handleAddressSelection(
    String value,
    String addNewAddressValue,
    List<AddressModel> addresses,
  ) {
    if (value == addNewAddressValue) {
      if (AuthGuard.requireAuth(context, ref)) {
        _showAddNewAddressDialog(context);
      }
    } else if (addresses.isNotEmpty) {
      final selectedAddress = addresses.firstWhere(
        (address) => address.id.toString() == value,
      );
      ref.read(bookingProvider.notifier).updateAddress(selectedAddress);
    }
  }

  Widget _buildUnauthenticatedButton() {
    return InkWell(
      onTap: () {
        AuthGuard.requireAuth(context, ref);
      },
      child: _buildDropdownButton('Home'),
    );
  }

  Future<void> _getCurrentLocationAddress() async {
    if (_currentLocationAddressName != null) {
      debugPrint('Location already fetched: $_currentLocationAddressName');
      return; // Already fetched
    }

    debugPrint('=== Starting location fetch ===');
    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      debugPrint('Location service enabled: $serviceEnabled');
      if (!serviceEnabled) {
        debugPrint('Location service is not enabled');
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          debugPrint('Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint('Location permission denied forever');
        return;
      }

      // Get current position
      Position? position;
      try {
        debugPrint('Attempting to get position... (kIsWeb: $kIsWeb)');
        if (kIsWeb) {
          // On web, getLastKnownPosition is not supported, so directly get current position
          debugPrint('Web platform: getting current position directly...');
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 10),
          );
          debugPrint(
              'Current position obtained on web: lat=${position.latitude}, lng=${position.longitude}');
        } else {
          // On mobile, try to get last known position first (faster)
          position = await Geolocator.getLastKnownPosition();
          debugPrint(
              'Last known position: ${position != null ? "found" : "null"}');
          if (position == null) {
            debugPrint('No last known position, getting current position...');
            // If no last known position, get current position
            position = await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.medium,
              timeLimit: const Duration(seconds: 10),
            );
            debugPrint(
                'Current position obtained: lat=${position.latitude}, lng=${position.longitude}');
          } else {
            debugPrint(
                'Using last known position: lat=${position.latitude}, lng=${position.longitude}');
          }
        }
      } catch (e) {
        debugPrint('Error getting position: $e');
        return;
      }

      // Get address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          // Combine location name and city name
          List<String> addressParts = [];

          // Get location name (subLocality or name)
          if (place.subLocality != null && place.subLocality!.isNotEmpty) {
            addressParts.add(place.subLocality!);
          } else if (place.name != null && place.name!.isNotEmpty) {
            addressParts.add(place.name!);
          }

          // Get city name (locality) - prioritize city name
          String? cityName;
          if (place.locality != null && place.locality!.isNotEmpty) {
            cityName = place.locality!;
          } else if (place.administrativeArea != null &&
              place.administrativeArea!.isNotEmpty) {
            cityName = place.administrativeArea!;
          }

          // Use city name if available, otherwise use location name, otherwise use combined
          String displayName;
          if (cityName != null && cityName.isNotEmpty) {
            // Prefer just city name for cleaner display
            displayName = cityName;
          } else if (addressParts.isNotEmpty) {
            displayName = addressParts.join(', ');
          } else {
            debugPrint('No address parts found');
            return;
          }

          debugPrint('Location fetched successfully: $displayName');
          if (mounted) {
            setState(() {
              _currentLocationAddressName = displayName;
              debugPrint(
                  'setState called - Updated _currentLocationAddressName to: $_currentLocationAddressName');
            });
          } else {
            debugPrint('Widget not mounted, cannot update state');
          }
        }
      } catch (e) {
        debugPrint('Error getting address from coordinates: $e');
      }
    } catch (e) {
      debugPrint('Error getting current location address: $e');
    }
  }

  void _showAddNewAddressDialog(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    if (isDesktop && !isTablet) {
      // Desktop web - use CommonWebModalSheet
      showDialog(
        context: context,
        builder: (dialogContext) => Builder(
          builder: (builderContext) {
            final screenHeight = MediaQuery.of(builderContext).size.height;
            final screenWidth = MediaQuery.of(builderContext).size.width;
            return CommonWebModalSheet(
              child: SizedBox(
                width: screenWidth * 0.5,
                height: screenHeight * 0.6,
                child: const AddNewAddressSheet(),
              ),
            );
          },
        ),
      );
    } else {
      // Mobile/Tablet - use existing method
      AddNewAddressSheet.show(context);
    }
  }
}
