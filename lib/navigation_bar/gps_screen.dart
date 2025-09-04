import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';

class GPSScreen extends StatefulWidget {
  const GPSScreen({super.key});

  @override
  State<GPSScreen> createState() => _GPSScreenState();
}

class _GPSScreenState extends State<GPSScreen> {
  GoogleMapController? _mapController; // Controller for managing Google Map
  LatLng? _currentPosition; // Stores the current GPS position

  @override
  void initState() {
    super.initState();
    _determinePosition(); // Request GPS position on initialization
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Por favor activa el servicio de ubicación"),
        ),
      );
      return;
    }

    // Check location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return; // Exit if still denied
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return; // Exit if permanently denied
    }

    // Get the current GPS position
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
    });

    // Move map camera to current position
    _mapController?.animateCamera(CameraUpdate.newLatLng(_currentPosition!));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentPosition == null
          // Show loading indicator until position is available
          ? const Center(child: CircularProgressIndicator())
          // Display Google Map centered at the current position
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition!,
                zoom: 16,
              ),
              myLocationEnabled: true, // Show user's location on the map
              myLocationButtonEnabled: true, // Enable "My Location" button
              onMapCreated: (controller) => _mapController = controller,
            ),
    );
  }
}
