import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

@RoutePage()
class LocationBottomSheetPage extends ConsumerStatefulWidget {
  const LocationBottomSheetPage({super.key});
  @override
  ConsumerState<LocationBottomSheetPage> createState() =>
      _LocationBottomSheetPageState();
}

class _LocationBottomSheetPageState
    extends ConsumerState<LocationBottomSheetPage> {
  GoogleMapController? mapController;
  final TextEditingController searchController = TextEditingController();
  final TextEditingController buildingController = TextEditingController();
  final TextEditingController flatController = TextEditingController();
  final TextEditingController directionsController = TextEditingController();
  final TextEditingController saveAsController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  LatLng selectedLocation =
      const LatLng(19.0760, 72.8777); // Default Mumbai coordinates
  String currentAddress = '';
  Set<Marker> markers = {};
  bool _isMapLoading = true;
  bool _mapDragging = false;
  CameraPosition? _lastPosition;

  @override
  void initState() {
    super.initState();
    _addMarker(selectedLocation);
    _getCurrentLocation();
  }

  Future<void> _addMarker(LatLng position) async {
    final BitmapDescriptor icon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(25, 20)),
      AppPaths.locationIcon,
    );

    setState(() {
      markers.clear();
      markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          icon: icon,
          position: position,
          draggable: true,
          onDragEnd: (newPosition) {
            setState(() {
              selectedLocation = newPosition;
              _getAddressFromLatLng(newPosition);
            });
          },
        ),
      );
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      // First check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enable location services'),
            ),
          );
        }
        return;
      }

      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Location permission denied'),
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Location permission permanently denied. Please enable in settings.'),
            ),
          );
        }
        return;
      }

      Position? position;

      // Try to get last known position first
      position = await Geolocator.getLastKnownPosition();

      if (position == null) {
        // If no last known position, try getting current position with different accuracy levels
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          ).timeout(
            const Duration(seconds: 3),
            onTimeout: () async {
              // If high accuracy times out, try with lower accuracy
              return await Geolocator.getCurrentPosition(
                desiredAccuracy: LocationAccuracy.medium,
                timeLimit: const Duration(seconds: 2),
              );
            },
          );
        } catch (e) {
          // If medium accuracy fails, try with lowest accuracy
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.lowest,
            timeLimit: const Duration(seconds: 2),
          );
        }
      }

      if (position != null && mounted) {
        setState(() {
          selectedLocation = LatLng(position!.latitude, position.longitude);
        });
        await _addMarker(selectedLocation);

        try {
          await _getAddressFromLatLng(selectedLocation).timeout(
            const Duration(seconds: 3),
          );
        } catch (e) {
          debugPrint('Error getting address: $e');
        }

        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: selectedLocation,
              zoom: 15,
            ),
          ),
        );
      } else {
        throw Exception('Could not get location');
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not get current location. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        final address = [
          if (place.name?.isNotEmpty == true) place.name,
          if (place.subLocality?.isNotEmpty == true) place.subLocality,
          if (place.locality?.isNotEmpty == true) place.locality,
          if (place.administrativeArea?.isNotEmpty == true)
            place.administrativeArea,
          if (place.postalCode?.isNotEmpty == true) place.postalCode,
        ].where((e) => e != null).join(', ');
        setState(() {
          currentAddress = address;
          searchController.text = address;
          pincodeController.text = place.postalCode ?? '';
          cityController.text = place.locality ?? '';
          stateController.text = place.administrativeArea ?? '';
          countryController.text = place.country ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
    }
  }

  Future<void> _handlePlaceSelection(Prediction prediction) async {
    try {
      List<Location> locations =
          await locationFromAddress(prediction.description!);
      if (locations.isNotEmpty) {
        final location = locations.first;
        final newPosition = LatLng(location.latitude, location.longitude);
        setState(() {
          selectedLocation = newPosition;
          searchController.text = prediction.description!;
          _addMarker(newPosition);
        });

        mapController?.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: newPosition,
              zoom: 15,
            ),
          ),
        );

        await _getAddressFromLatLng(newPosition);
      }
    } catch (e) {
      debugPrint('Error selecting place: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error finding location. Please try again.'),
          ),
        );
      }
    }
  }

  Future<void> saveAddress() async {
    ref.read(isLoadingProvider.notifier).state = true;
    final AddressModel addressModel = AddressModel(
      id: const Uuid().v4(),
      buildingNo: buildingController.text.trim(),
      houseNo: flatController.text.trim(),
      addressType: saveAsController.text.trim(),
      nearestLandmark: directionsController.text.trim(),
      fullAddress: currentAddress,
      latitude: selectedLocation.latitude.toString(),
      longitude: selectedLocation.longitude.toString(),
      city: cityController.text.trim(),
      state: stateController.text.trim(),
      country: countryController.text.trim(),
      pincode: pincodeController.text.trim(),
      createdBy: ref.read(sharedPrefsProvider).getString(PrefKeys.userId) ?? '',
      isDeleted: false,
    );
    final addressRes =
        await ref.read(userRepositoryProvider).addAddress(addressModel);
    addressRes.fold((failToAddAddress) {
      ref.read(isLoadingProvider.notifier).state = false;
      Fluttertoast.showToast(
          msg: failToAddAddress.message ?? 'Something went wrong');
    }, (addressAddes) {
      ref.read(isLoadingProvider.notifier).state = false;
      Fluttertoast.showToast(msg: 'Address added successfully');
      context.router.replaceAll([
        const HomeRoute(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final sharedPrefs = ref.watch(sharedPrefsProvider);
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
                      child: Expanded(
                        child: Text('Confirm location',
                            style: appTextTheme.titleMedium),
                      ),
                    ),
                    verticalSpaceRegular,
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollController,
                        physics: const ClampingScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: GooglePlaceAutoCompleteTextField(
                                textEditingController: searchController,
                                googleAPIKey: Config.googleMapApiKey,
                                inputDecoration: const InputDecoration(
                                  filled: true,
                                  fillColor: Colors.white,
                                  hintText: 'Search location',
                                  prefixIcon: Icon(
                                    Icons.search,
                                    color: AppColors.greyColor,
                                  ),
                                ),
                                debounceTime: 800,
                                countries: const ["in"],
                                isLatLngRequired: true,
                                getPlaceDetailWithLatLng:
                                    (Prediction prediction) {
                                  _handlePlaceSelection(prediction);
                                },
                                itemClick: (Prediction prediction) {
                                  _handlePlaceSelection(prediction);
                                },
                                isCrossBtnShown: false,
                                itemBuilder: (context, index, prediction) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 8),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.location_on_outlined),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                prediction.structuredFormatting
                                                        ?.mainText ??
                                                    '',
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold),
                                              ),
                                              if (prediction
                                                      .structuredFormatting
                                                      ?.secondaryText !=
                                                  null)
                                                Text(
                                                  prediction
                                                      .structuredFormatting!
                                                      .secondaryText!,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),

                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              child: Text('Use my current location',
                                  style: appTextTheme.titleSmall),
                            ),

                            // Map
                            Container(
                              height: 250,
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Stack(
                                children: [
                                  GoogleMap(
                                    initialCameraPosition: CameraPosition(
                                      target: selectedLocation,
                                      zoom: 15,
                                    ),
                                    onMapCreated: (controller) {
                                      mapController = controller;
                                      setState(() {
                                        _isMapLoading = false;
                                      });
                                    },
                                    markers: markers,
                                    onTap: (position) async {
                                      setState(() {
                                        selectedLocation = position;
                                      });
                                      await _addMarker(position);
                                      _getAddressFromLatLng(position);
                                    },
                                    onCameraMove: (CameraPosition position) {
                                      _lastPosition = position;
                                      if (!_mapDragging) {
                                        setState(() {
                                          _mapDragging = true;
                                        });
                                      }
                                    },
                                    onCameraIdle: () {
                                      setState(() {
                                        _mapDragging = false;
                                      });
                                      if (_lastPosition != null) {
                                        _getAddressFromLatLng(LatLng(
                                          _lastPosition!.target.latitude,
                                          _lastPosition!.target.longitude,
                                        ));
                                      }
                                    },
                                    myLocationEnabled: true,
                                    myLocationButtonEnabled: false,
                                    zoomGesturesEnabled: true,
                                    minMaxZoomPreference:
                                        const MinMaxZoomPreference(3, 20),
                                    zoomControlsEnabled: true,
                                    mapToolbarEnabled: true,
                                    compassEnabled: true,
                                    rotateGesturesEnabled: true,
                                    scrollGesturesEnabled: true,
                                    tiltGesturesEnabled: true,
                                    liteModeEnabled: false,
                                    mapType: MapType.normal,
                                    gestureRecognizers: <Factory<
                                        OneSequenceGestureRecognizer>>{
                                      Factory<OneSequenceGestureRecognizer>(
                                        () => EagerGestureRecognizer(),
                                      ),
                                    },
                                  ),
                                  if (_isMapLoading)
                                    Container(
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                  if (_mapDragging)
                                    const Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Card(
                                        child: Padding(
                                          padding: EdgeInsets.all(8.0),
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                          'Pin your exact location on the map',
                                          style: appTextTheme.displaySmall),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                                Colors.black.withOpacity(0.1),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: IconButton(
                                        onPressed: _getCurrentLocation,
                                        icon: const Icon(Icons
                                            .gps_fixed), // Updated location icon
                                        color: const Color(
                                            0xFF6750A4), // Purple color from the image
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Form fields
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  TextField(
                                    controller: buildingController,
                                    decoration: const InputDecoration(
                                      hintText: 'Building name',
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                  verticalSpaceLessThanRegular,
                                  TextField(
                                    controller: flatController,
                                    decoration: const InputDecoration(
                                      hintText: 'House / Flat / Floor number',
                                    ),
                                  ),
                                  verticalSpaceLessThanRegular,
                                  TextField(
                                    controller: directionsController,
                                    decoration: const InputDecoration(
                                      hintText:
                                          'Directions to reach (optional)',
                                    ),
                                  ),
                                  verticalSpaceLessThanRegular,
                                  TextField(
                                    controller: saveAsController,
                                    decoration: const InputDecoration(
                                      hintText: 'Save as',
                                    ),
                                  ),
                                  verticalSpaceRegular,
                                  ElevatedButton(
                                    onPressed: saveAddress,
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
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    mapController?.dispose();
    searchController.dispose();
    buildingController.dispose();
    flatController.dispose();
    directionsController.dispose();
    saveAsController.dispose();
    super.dispose();
  }
}
