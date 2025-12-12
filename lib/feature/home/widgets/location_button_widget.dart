import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/provider/fetch_address_provider.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/widgets/sub_widget/saved_address_task_widget.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/constants/paths.dart';

class LocationButtonWidget extends ConsumerStatefulWidget {
  final String fallbackText;
  final TextStyle? textStyle;
  final double? iconHeight;
  final double? iconWidth;
  final Color? iconColor;

  const LocationButtonWidget({
    super.key,
    this.fallbackText = 'Home',
    this.textStyle,
    this.iconHeight,
    this.iconWidth,
    this.iconColor,
  });

  @override
  ConsumerState<LocationButtonWidget> createState() =>
      _LocationButtonWidgetState();
}

class _LocationButtonWidgetState extends ConsumerState<LocationButtonWidget> {
  String? _currentLocationAddressName;

  @override
  Widget build(BuildContext context) {
    final bookingData = ref.watch(bookingProvider);
    final addressesAsync = ref.watch(addressProvider);

    // Trigger current location fetch if needed when addresses are loaded
    addressesAsync.whenData((addresses) {
      if (addresses.isEmpty && _currentLocationAddressName == null) {
        _getCurrentLocationAddress();
      }
    });

    // Determine which address name to display
    // First priority: Check if there's a selected address in bookingProvider (when user selects from modal)
    // Second priority: Check saved addresses (first address)
    // Third priority: Use current location address
    // Fallback: Show fallbackText
    String displayName = widget.fallbackText;

    // First priority: Check bookingProvider for selected address
    if (bookingData.address?.addressName != null &&
        bookingData.address!.addressName!.isNotEmpty) {
      displayName = bookingData.address!.addressName!;
    } else {
      // Second priority: Check saved addresses
      displayName = addressesAsync.when(
        data: (addresses) {
          if (addresses.isNotEmpty &&
              addresses.first.addressName != null &&
              addresses.first.addressName!.isNotEmpty) {
            return addresses.first.addressName!;
          } else {
            // Third priority: If no saved addresses, use current location address
            if (_currentLocationAddressName == null) {
              _getCurrentLocationAddress();
            }
            return _currentLocationAddressName ?? widget.fallbackText;
          }
        },
        loading: () {
          // While loading, try to get current location if not already fetched
          if (_currentLocationAddressName == null) {
            _getCurrentLocationAddress();
          }
          return _currentLocationAddressName ?? widget.fallbackText;
        },
        error: (_, __) {
          // On error, try to get current location
          if (_currentLocationAddressName == null) {
            _getCurrentLocationAddress();
          }
          return _currentLocationAddressName ?? widget.fallbackText;
        },
      );
    }

    // Default text style if not provided
    final defaultTextStyle = appTextTheme.titleSmall?.copyWith(
      fontSize: 16.sp,
      color: AppColors.secondary,
    );

    // Default icon size if not provided
    final defaultIconHeight = widget.iconHeight ?? 8;
    final defaultIconWidth = widget.iconWidth ?? 8;
    final defaultIconColor = widget.iconColor ?? AppColors.secondary;

    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const SavedAddressModelSheet(),
        );
      },
      child: Row(
        children: [
          Text(
            displayName,
            style: widget.textStyle ?? defaultTextStyle,
          ),
          horizontalSpaceSmall,
          SvgPicture.asset(
            SvgPaths.arrowDownIcon,
            height: defaultIconHeight,
            width: defaultIconWidth,
            color: defaultIconColor,
          ),
        ],
      ),
    );
  }

  Future<void> _getCurrentLocationAddress() async {
    if (_currentLocationAddressName != null) return; // Already fetched

    try {
      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          return;
        }
      }

      // Get current position
      Position? position;
      try {
        if (!kIsWeb) {
          position = await Geolocator.getLastKnownPosition();
        }
        if (position == null) {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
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

          // Get city name (locality)
          if (place.locality != null && place.locality!.isNotEmpty) {
            addressParts.add(place.locality!);
          }

          // Combine location name and city name
          if (addressParts.isNotEmpty) {
            final combinedName = addressParts.join(', ');
            if (mounted) {
              setState(() {
                _currentLocationAddressName = combinedName;
              });
            }
          }
        }
      } catch (e) {
        debugPrint('Error getting address from coordinates: $e');
      }
    } catch (e) {
      debugPrint('Error getting current location address: $e');
    }
  }
}

