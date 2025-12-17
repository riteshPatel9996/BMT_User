import 'dart:convert';

import 'package:bookmytask/core/services/http/dio_http_service.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/core/widgets/select_location/repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';

class LocationSelectionWidget extends ConsumerStatefulWidget {
  final Function(
      String? buildingName,
      String? houseFlatFloorNo,
      String? directionsToLocation,
      String? pincode,
      String? area,
      String? coordinates,
      String? saveAs) onLocationSelected;
  final GlobalKey<FormState>? formKey;
  final dynamic initialAddressData;

  const LocationSelectionWidget({
    super.key,
    required this.onLocationSelected,
    this.formKey,
    this.initialAddressData,
  });

  @override
  ConsumerState<LocationSelectionWidget> createState() =>
      _LocationSelectionWidgetState();
}

class _LocationSelectionWidgetState
    extends ConsumerState<LocationSelectionWidget> {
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
  bool _showPincodeField = false;
  bool get isEditMode => widget.initialAddressData != null;

  @override
  void initState() {
    super.initState();

    if (isEditMode) {
      // Initialize form fields with address data
      final address = widget.initialAddressData;
      buildingController.text = address.buildingName ?? '';
      flatController.text = address.houseFlatFloorNo ?? '';
      directionsController.text = address.directionsToLocation ?? '';
      saveAsController.text = address.addressName ?? '';
      pincodeController.text = address.pincode ?? '';
      cityController.text = address.area ?? '';

      // Initialize with the address coordinates if available
      if (address.coordinates != null && address.coordinates.isNotEmpty) {
        try {
          // Handle PostgreSQL point format: "(lat,lng)" or "lat,lng"
          String coordString = address.coordinates.trim();
          if (coordString.startsWith('(') && coordString.endsWith(')')) {
            coordString = coordString.substring(1, coordString.length - 1);
          }
          
          final coords = coordString.split(',');
          if (coords.length == 2) {
            final lat = double.tryParse(coords[0].trim());
            final lng = double.tryParse(coords[1].trim());
            if (lat != null &&
                lng != null &&
                lat >= -90 &&
                lat <= 90 &&
                lng >= -180 &&
                lng <= 180) {
              selectedLocation = LatLng(lat, lng);
              debugPrint(
                  'Setting initial coordinates in edit mode: $lat, $lng');
            } else {
              debugPrint('Invalid coordinate values in edit mode: lat=$lat, lng=$lng. Attempting to geocode address.');
              // Try to geocode the address to get coordinates
              _geocodeAddressFromFields(address);
            }
          } else {
            debugPrint(
                'Invalid coordinate format in edit mode: ${address.coordinates}. Attempting to geocode address.');
            // Try to geocode the address to get coordinates
            _geocodeAddressFromFields(address);
          }
        } catch (e) {
          debugPrint('Error parsing coordinates in edit mode: $e. Attempting to geocode address.');
          // Try to geocode the address to get coordinates
          _geocodeAddressFromFields(address);
        }
      } else {
        debugPrint('No coordinates provided in edit mode. Attempting to geocode address.');
        // Try to geocode the address to get coordinates
        _geocodeAddressFromFields(address);
      }

      searchController.text = [
        address.buildingName,
        address.area,
        address.pincode,
      ].where((item) => item != null && item.isNotEmpty).join(', ');

      // Trigger a one-time update to parent
      Future.microtask(() => updateLocationData());
    } else {
      // Only get current location in non-edit mode by default
      _getCurrentLocation();
    }

    // Add listeners to controllers
    buildingController.addListener(_updateParentData);
    flatController.addListener(_updateParentData);
    directionsController.addListener(_updateParentData);
    saveAsController.addListener(_updateParentData);
    pincodeController.addListener(_updateParentData);
  }

  void _updateParentData() {
    updateLocationData();
  }

  @override
  void dispose() {
    buildingController.removeListener(_updateParentData);
    flatController.removeListener(_updateParentData);
    directionsController.removeListener(_updateParentData);
    saveAsController.removeListener(_updateParentData);
    pincodeController.removeListener(_updateParentData);
    mapController?.dispose();
    searchController.dispose();
    buildingController.dispose();
    flatController.dispose();
    directionsController.dispose();
    saveAsController.dispose();
    pincodeController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    super.dispose();
  }

  Future<void> _addMarker(LatLng position) async {
    try {
      debugPrint('📍 Adding marker at: ${position.latitude}, ${position.longitude}');
      // Create a custom dark purple marker
      final BitmapDescriptor icon =
          BitmapDescriptor.defaultMarkerWithHue(270.0); // Dark purple hue

      if (mounted) {
        setState(() {
          markers.clear();
          markers.add(
            Marker(
              markerId: const MarkerId('selected_location'),
              icon: icon,
              position: position,
              draggable: true,
              onDragEnd: (newPosition) {
                if (mounted) {
                  setState(() {
                    selectedLocation = newPosition;
                  });
                  _getAddressFromLatLng(newPosition);
                }
              },
            ),
          );
        });
        debugPrint('📍 Marker added successfully. Total markers: ${markers.length}');
      }
    } catch (e) {
      debugPrint('❌ Error adding marker: $e');
      // Fallback to default marker if custom fails
      if (mounted) {
        setState(() {
          markers.clear();
          markers.add(
            Marker(
              markerId: const MarkerId('selected_location'),
              position: position,
              draggable: true,
              onDragEnd: (newPosition) {
                if (mounted) {
                  setState(() {
                    selectedLocation = newPosition;
                  });
                  _getAddressFromLatLng(newPosition);
                }
              },
            ),
          );
        });
        debugPrint('📍 Fallback marker added');
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    if (!mounted) return;

    try {
      // First check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enable location services'),
              duration: Duration(seconds: 3),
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
                duration: Duration(seconds: 3),
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                  'Location permission permanently denied. Please enable in settings.'),
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () async {
                  await Geolocator.openAppSettings();
                },
              ),
            ),
          );
        }
        return;
      }

      // Show loading indicator
      if (mounted) {
        setState(() {
          _isMapLoading = true;
        });
      }

      Position? position;

      try {
        // Try to get last known position first
        if (!kIsWeb) {
          position = await Geolocator.getLastKnownPosition();
        }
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
      } catch (e) {
        debugPrint('Error getting position: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error getting location: ${e.toString()}'),
              duration: const Duration(seconds: 3),
            ),
          );
        }
      } finally {
        // Hide loading indicator regardless of success/failure
        if (mounted) {
          setState(() {
            _isMapLoading = false;
          });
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
            onTimeout: () {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Address lookup timed out, please try again'),
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
          );
        } catch (e) {
          debugPrint('Error getting address: $e');
        }

        _animateToPosition(selectedLocation);
      } else {
        throw Exception('Could not get location');
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not get current location: ${e.toString()}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      // Ensure loading state is reset
      if (mounted) {
        setState(() {
          _isMapLoading = false;
        });
      }
    }
  }

  /// Geocode address from available fields when coordinates are invalid or missing
  Future<void> _geocodeAddressFromFields(dynamic address) async {
    try {
      // Build address string from available fields
      final addressParts = [
        address.buildingName,
        address.houseFlatFloorNo,
        address.area,
        address.pincode,
      ].where((item) => item != null && item.toString().trim().isNotEmpty)
          .map((item) => item.toString().trim())
          .toList();

      if (addressParts.isEmpty) {
        debugPrint('No address fields available for geocoding');
        return;
      }

      final addressString = addressParts.join(', ');
      debugPrint('Geocoding address: $addressString');

      final location = await ref
          .read(selectLocationRepositoryProvider)
          .getLocationFromAddress(address: addressString);

      if (location != null && mounted) {
        setState(() {
          selectedLocation = LatLng(location.latitude, location.longitude);
        });
        debugPrint(
            'Successfully geocoded address to: ${location.latitude}, ${location.longitude}');
        
        // Add marker and animate to location after a short delay to ensure map is ready
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _addMarker(selectedLocation);
            _animateToPosition(selectedLocation);
          }
        });
      } else {
        debugPrint('Failed to geocode address: $addressString');
        // Don't set a default location - let user manually select
      }
    } catch (e) {
      debugPrint('Error geocoding address: $e');
      // Don't set a default location - let user manually select
    }
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await ref.read(selectLocationRepositoryProvider).getPlacemarkFromCoordinates(
        latitude: position.latitude,
        longitude: position.longitude,
       
      );
      if (!mounted) return;

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];

        // Create a full address for the search field only
        String formattedAddress = [
          place.name,
          place.thoroughfare,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode,
        ].where((item) => item != null && item.isNotEmpty).join(', ');

        setState(() {
          // Only update the search text field with the address
          searchController.text = formattedAddress;

          // Keep showing pincode field if needed
          _showPincodeField =
              place.postalCode == null || place.postalCode!.isEmpty;

          // When not in edit mode, auto-fill the form fields
          if (!isEditMode) {
            // Auto-fill fields for new address
            buildingController.text = place.name ?? place.thoroughfare ?? '';
            flatController.text = place.subThoroughfare ?? '';
            directionsController.text = '';
            pincodeController.text = place.postalCode ?? '';
            cityController.text = place.locality ?? '';
          }
        });

        updateLocationData();
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
      if (mounted) {
        setState(() {
          _showPincodeField = true;
        });

        // Show an error message to the user
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Could not retrieve address details: ${e.toString()}'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _handlePlaceSelection(Prediction prediction) async {
    try {
      final location  =
          await ref.read(selectLocationRepositoryProvider).getLocationFromAddress(address: prediction.description!);
      if (location != null) {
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

  void updateLocationData() {
    try {
      String coordinates =
          "${selectedLocation.latitude},${selectedLocation.longitude}";
      widget.onLocationSelected(
          buildingController.text.trim(),
          flatController.text.trim(),
          directionsController.text.trim(),
          pincodeController.text.trim(),
          cityController.text.trim(),
          coordinates,
          saveAsController.text.trim());
    } catch (e) {
      debugPrint('Error updating location data: $e');
    }
  }

  // Helper method to animate camera to a position
  void _animateToPosition(LatLng position) {
    if (mapController != null) {
      try {
        debugPrint(
            'Animating to position: ${position.latitude}, ${position.longitude}');
        mapController!.animateCamera(
          CameraUpdate.newCameraPosition(
            CameraPosition(
              target: position,
              zoom: 15,
            ),
          ),
        );
      } catch (e) {
        debugPrint('Error animating camera: $e');
      }
    } else {
      debugPrint('Map controller is null, cannot animate');
    }
  }

  // Helper method to initialize the map with the correct location
  void _initializeMapForEditMode() {
    if (!isEditMode || widget.initialAddressData?.coordinates == null) return;

    try {
      // Handle PostgreSQL point format: "(lat,lng)" or "lat,lng"
      String coordString = widget.initialAddressData!.coordinates!.trim();
      if (coordString.startsWith('(') && coordString.endsWith(')')) {
        coordString = coordString.substring(1, coordString.length - 1);
      }
      
      final coords = coordString.split(',');
      if (coords.length == 2) {
        final lat = double.tryParse(coords[0].trim());
        final lng = double.tryParse(coords[1].trim());
        if (lat != null &&
            lng != null &&
            lat >= -90 &&
            lat <= 90 &&
            lng >= -180 &&
            lng <= 180) {
          // Ensure selectedLocation is set to these exact coordinates
          selectedLocation = LatLng(lat, lng);

          // Clear any existing markers and add a new one at this exact location
          markers.clear();
          _addMarker(selectedLocation);

          // Animate to the location if map controller is available
          if (mapController != null) {
            _animateToPosition(selectedLocation);
          }

          debugPrint(
              'Initialized map with exact coordinates from model: $lat, $lng');
        } else {
          debugPrint('Invalid coordinates in _initializeMapForEditMode, attempting geocoding');
          _geocodeAddressFromFields(widget.initialAddressData!);
        }
      } else {
        debugPrint('Invalid coordinate format in _initializeMapForEditMode, attempting geocoding');
        _geocodeAddressFromFields(widget.initialAddressData!);
      }
    } catch (e) {
      debugPrint('Error initializing map with coordinates: $e, attempting geocoding');
      _geocodeAddressFromFields(widget.initialAddressData!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGreaterThanTablet =
        ResponsiveBreakpoints.of(context).largerThan(TABLET);
    return Expanded(
      child: SingleChildScrollView(
        controller: ScrollController(),
        physics: const ClampingScrollPhysics(),
        child: Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpaceRegular,
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: isGreaterThanTablet ? 8 : 16),
                child: GooglePlaceAutoCompleteTextField(
                  textEditingController: searchController,
                  googleAPIKey: Config.googlePlacesApiKey,
                  dio: ref.read(dioHttpServiceProvider).apiClient,
                  inputDecoration: const InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    hintText: 'Search location',
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppColors.thirdColor,
                    ),
                  ),
                  debounceTime: 800,
                  countries: const ["in"],
                  isLatLngRequired: true,
                  getPlaceDetailWithLatLng: (Prediction prediction) {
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  prediction.structuredFormatting?.mainText ??
                                      '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                if (prediction
                                        .structuredFormatting?.secondaryText !=
                                    null)
                                  Text(
                                    prediction
                                        .structuredFormatting!.secondaryText!,
                                    style: TextStyle(
                                      fontSize: kIsWeb ? 12 : 12.sp,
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
                padding: EdgeInsets.symmetric(
                    horizontal: isGreaterThanTablet ? 8 : 16, vertical: 8),
                child: Text('Use my current location',
                    style: appTextTheme.titleSmall),
              ),

              // Map
              Container(
                height: 250,
                margin: EdgeInsets.symmetric(
                    horizontal: isGreaterThanTablet ? 8 : 16),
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
                        debugPrint('🗺️ GoogleMap: Map created successfully!');
                        debugPrint('🗺️ Map controller: $controller');
                        debugPrint('🗺️ Initial position: ${selectedLocation.latitude}, ${selectedLocation.longitude}');
                        debugPrint('🗺️ Map container size: ${context.size}');
                        mapController = controller;
                        setState(() {
                          _isMapLoading = false;
                        });

                        // When map is created, animate to the selected location
                        Future.delayed(const Duration(milliseconds: 500), () {
                          debugPrint('🗺️ Adding marker and animating to position...');
                          if (isEditMode &&
                              widget.initialAddressData?.coordinates != null) {
                            // In edit mode, make sure we're showing the exact coordinates from the model
                            _initializeMapForEditMode();
                          } else {
                            // For new addresses, add marker at current/default location
                            if (markers.isEmpty) {
                              _addMarker(selectedLocation);
                            }
                            _animateToPosition(selectedLocation);
                          }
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
                      minMaxZoomPreference: const MinMaxZoomPreference(3, 20),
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
                            isEditMode
                                ? 'Update location if needed'
                                : 'Pin your exact location on the map',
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
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: _getCurrentLocation,
                          icon: const Icon(
                            Icons.gps_fixed,
                            color: Color(0xFF6750A4),
                          ),
                          tooltip: 'Get current location',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form fields
              isGreaterThanTablet
                  ? _formFieldsForLargeScreen()
                  : _formFieldsForSmallScreen(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formFieldsForSmallScreen() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: buildingController,
            decoration: const InputDecoration(
              hintText: 'Building name',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter building name';
              }
              return null;
            },
          ),
          verticalSpaceLessThanRegular,
          TextFormField(
            controller: flatController,
            decoration: const InputDecoration(
              hintText: 'House / Flat / Floor number',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter house/flat/floor number';
              }
              return null;
            },
          ),
          verticalSpaceLessThanRegular,
          if (_showPincodeField)
            TextFormField(
              controller: pincodeController,
              decoration: const InputDecoration(
                hintText: 'Enter pincode',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter pincode';
                }
                if (value.length != 6) {
                  return 'Pincode must be 6 digits';
                }
                // Validate pincode contains only numbers
                if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                  return 'Pincode must contain only digits';
                }
                return null;
              },
            ),
          if (_showPincodeField) verticalSpaceLessThanRegular,
          TextFormField(
            controller: directionsController,
            decoration: const InputDecoration(
              hintText: 'Directions to reach (optional)',
            ),
          ),
          verticalSpaceLessThanRegular,
          TextFormField(
            controller: saveAsController,
            decoration: const InputDecoration(
              hintText: 'Save as',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a name for this address';
              }
              return null;
            },
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }

  Widget _formFieldsForLargeScreen() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: TextFormField(
                controller: buildingController,
                decoration: const InputDecoration(
                  hintText: 'Building name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter building name';
                  }
                  return null;
                },
              ),
            ),
            horizontalSpaceRegular,
            Expanded(
              child: TextFormField(
                controller: flatController,
                decoration: const InputDecoration(
                  hintText: 'House / Flat / Floor number',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter house/flat/floor number';
                  }
                  return null;
                },
              ),
            ),
          ]),
          verticalSpaceLessThanRegular,
          TextFormField(
            controller: directionsController,
            decoration: const InputDecoration(
              hintText: 'Directions to reach (optional)',
            ),
          ),
          verticalSpaceLessThanRegular,
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: saveAsController,
                  decoration: const InputDecoration(
                    hintText: 'Save as',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a name for this address';
                    }
                    return null;
                  },
                ),
              ),
              if (_showPincodeField) ...[
                horizontalSpaceRegular,
                Expanded(
                  child: TextFormField(
                    controller: pincodeController,
                    decoration: const InputDecoration(
                      hintText: 'Enter pincode',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter pincode';
                      }
                      if (value.length != 6) {
                        return 'Pincode must be 6 digits';
                      }
                      // Validate pincode contains only numbers
                      if (!RegExp(r'^[0-9]+$').hasMatch(value)) {
                        return 'Pincode must contain only digits';
                      }
                      return null;
                    },
                  ),
                ),
              ]
            ],
          ),
          verticalSpaceRegular,
        ],
      ),
    );
  }
}
