import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

class MapScreen extends StatefulWidget {
  final VoidCallback onBack;
  const MapScreen({super.key, required this.onBack});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  final TextEditingController _searchController = TextEditingController();

  // CUI Sahiwal Center
  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(30.6424, 73.1477),
    zoom: 17.0,
  );

  // Sirf Search ke liye coordinates (Taake map wahan zoom ho jaye)
  final List<Map<String, dynamic>> _searchLocations = [
    {'name': 'CS Department', 'lat': 30.6425, 'lng': 73.1478},
    {'name': 'Library', 'lat': 30.6428, 'lng': 73.1475},
    {'name': 'Cafeteria', 'lat': 30.6426, 'lng': 73.1479},
    {'name': 'Masjid', 'lat': 30.6430, 'lng': 73.1476},
    {'name': 'Admin Block', 'lat': 30.6420, 'lng': 73.1482},
  ];

  // Search Function
  void _searchLocation(String query) async {
    if (query.isEmpty) return;
    String q = query.toLowerCase();

    try {
      final result = _searchLocations.firstWhere(
            (loc) => loc['name'].toString().toLowerCase().contains(q),
      );

      // Map ko us location par le jayein
      final GoogleMapController controller = await _controller.future;
      controller.animateCamera(CameraUpdate.newLatLngZoom(
        LatLng(result['lat'], result['lng']), 18.5,
      ));

      FocusScope.of(context).unfocus();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location not found!'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // GOOGLE MAP (Bina kisi extra pins ke)
          GoogleMap(
            mapType: MapType.hybrid, // Satellite view
            initialCameraPosition: _initialPosition,
            onMapCreated: (GoogleMapController controller) {
              _controller.complete(controller);
            },
            myLocationEnabled: true, // Aapki location ka blue dot dikhega
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            buildingsEnabled: true, // Buildings 3D effect ke liye
          ),

          // SEARCH BAR
          Positioned(
            top: 50, left: 20, right: 20,
            child: Row(
              children: [
                GestureDetector(
                  onTap: widget.onBack,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: _glassDecoration(),
                    child: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                    decoration: _glassDecoration(),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: _searchLocation,
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'Search department (e.g. CS, Library)',
                        hintStyle: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                        icon: const Icon(Icons.search, color: Colors.white70),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // RECENTER BUTTON
          Positioned(
            bottom: 40, right: 20,
            child: GestureDetector(
              onTap: () async {
                final GoogleMapController controller = await _controller.future;
                controller.animateCamera(CameraUpdate.newCameraPosition(_initialPosition));
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: _glassDecoration(),
                child: const Icon(Icons.my_location, color: Colors.blueAccent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Colors.black.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
    );
  }
}