import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/gestures.dart';
import 'dart:io' show Platform;

import '../theme/app_colors.dart';
import '../theme/text_theme.dart';
import '../constants/paths.dart';

class GoogleMapPickerWidget extends StatefulWidget {
  final void Function(LatLng position, String address)? onLocationSelected;
  final LatLng? initialLocation;
  final String? markerIconPath;
  final bool showLocationButton;
  final bool showMapTypeButton;
  final String? headerText;

  const GoogleMapPickerWidget({
    Key? key,
    this.onLocationSelected,
    this.initialLocation,
    this.markerIconPath,
    this.showLocationButton = true,
    this.showMapTypeButton = true,
    this.headerText,
  }) : super(key: key);

  @override
  State<GoogleMapPickerWidget> createState() => _GoogleMapPickerWidgetState();
}

class _GoogleMapPickerWidgetState extends State<GoogleMapPickerWidget> {
  GoogleMapController? mapController;
  late LatLng selectedLocation;
  Set<Marker> markers = {};
  bool _isMapLoading = true;
  bool _mapDragging = false;
  CameraPosition? _lastPosition;

  @override
  void initState() {
    super.initState();
    selectedLocation = widget.initialLocation ?? const LatLng(19.0760, 72.8777);
    _addMarker(selectedLocation);
    if (widget.initialLocation == null) {
      _getCurrentLocation();
    }
  }

  Future<void> _addMarker(LatLng position) async {
    BitmapDescriptor icon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(
        size: Size(48, 48),
        devicePixelRatio: 2.5,
      ),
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
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError('Please enable location services');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('Location permission denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showError('Location permission permanently denied. Please enable in settings.');
        return;
      }

      Position? position = await _getPositionWithFallback();
      if (position != null && mounted) {
        setState(() {
          selectedLocation = LatLng(position.latitude, position.longitude);
        });
        await _addMarker(selectedLocation);
        await _getAddressFromLatLng(selectedLocation);
        _animateToPosition(selectedLocation);
      }
    } catch (e) {
      debugPrint('Error getting location: $e');
      _showError('Could not get current location. Please try again.');
    }
  }

  Future<Position?> _getPositionWithFallback() async {
    Position? position = await Geolocator.getLastKnownPosition();

    if (position == null) {
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        ).timeout(
          const Duration(seconds: 3),
          onTimeout: () async {
            return await Geolocator.getCurrentPosition(
              desiredAccuracy: LocationAccuracy.medium,
              timeLimit: const Duration(seconds: 2),
            );
          },
        );
      } catch (e) {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.lowest,
          timeLimit: const Duration(seconds: 2),
        );
      }
    }
    return position;
  }

  Future<void> _getAddressFromLatLng(LatLng position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isNotEmpty && widget.onLocationSelected != null) {
        Placemark place = placemarks[0];
        final address = [
          if (place.name?.isNotEmpty == true) place.name,
          if (place.subLocality?.isNotEmpty == true) place.subLocality,
          if (place.locality?.isNotEmpty == true) place.locality,
          if (place.administrativeArea?.isNotEmpty == true) place.administrativeArea,
          if (place.postalCode?.isNotEmpty == true) place.postalCode,
        ].where((e) => e != null).join(', ');

        widget.onLocationSelected!(position, address);
      }
    } catch (e) {
      debugPrint('Error getting address: $e');
    }
  }

  void _animateToPosition(LatLng position) {
    mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: position,
          zoom: 15,
        ),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Container(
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
                setState(() => _isMapLoading = false);
              },
              markers: markers,
              onTap: (position) async {
                setState(() => selectedLocation = position);
                await _addMarker(position);
                _getAddressFromLatLng(position);
              },
              onCameraMove: (position) {
                _lastPosition = position;
                if (!_mapDragging) setState(() => _mapDragging = true);
              },
              onCameraIdle: () {
                setState(() => _mapDragging = false);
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
              zoomControlsEnabled: true,
              mapToolbarEnabled: widget.showMapTypeButton,
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
              mapType: MapType.normal,
              compassEnabled: true,
              rotateGesturesEnabled: true,
              scrollGesturesEnabled: true,
              tiltGesturesEnabled: true,
              liteModeEnabled: false,
              minMaxZoomPreference: const MinMaxZoomPreference(3, 20),
            ),
            if (_isMapLoading)
              Container(
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Pin your exact location on the map',
                  style: appTextTheme.displaySmall?.copyWith(color: Colors.white),
                ),
              ),
            ),
            if (widget.showLocationButton)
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
                    icon: const Icon(Icons.gps_fixed),
                    color: const Color(0xFF6750A4),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    mapController?.dispose();
    super.dispose();
  }
}