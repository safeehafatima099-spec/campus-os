import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Apni files ke imports (Ensure karein ke path sahi ho)
import '../models/bus_record.dart';
import 'qr_scanner_screen.dart';

class BusTrackingScreen extends StatefulWidget {
  final String routeName;
  final String driverName;
  final String busNo;

  const BusTrackingScreen({
    super.key,
    required this.routeName,
    required this.driverName,
    required this.busNo,
  });

  @override
  State<BusTrackingScreen> createState() => _BusTrackingScreenState();
}

class _BusTrackingScreenState extends State<BusTrackingScreen> {
  final MapController _mapController = MapController();

  // Mock Bus Route (Sahiwal to Campus)
  final List<LatLng> _routePoints = [
    const LatLng(30.6682, 73.1114), // Start
    const LatLng(30.6650, 73.1090),
    const LatLng(30.6600, 73.1050),
    const LatLng(30.6550, 73.1000), // End
  ];

  LatLng _currentBusPosition = const LatLng(30.6682, 73.1114);
  int _currentPointIndex = 0;
  Timer? _simulationTimer;
  bool _isMoving = false;

  // Entry/Exit Time variables
  String? _entryTime;
  String? _exitTime;
  bool _hasEntered = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTimes();
    _startSimulation();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }

  // Pehle se saved time load karein
  Future<void> _loadSavedTimes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recordsJson = prefs.getStringList('bus_records') ?? [];
      for (var recordStr in recordsJson) {
        final record = BusRecord.fromJson(jsonDecode(recordStr));
        if (record.busNo == widget.busNo) {
          setState(() {
            _entryTime = _formatTime(record.entryTime);
            _exitTime = record.exitTime != null ? _formatTime(record.exitTime!) : null;
            _hasEntered = record.exitTime == null;
          });
          break;
        }
      }
    } catch (e) {
      print("Error loading times: $e");
    }
  }

  // Time save karein
  Future<void> _saveTime(bool isEntry) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      var recordsJson = prefs.getStringList('bus_records') ?? [];
      bool found = false;

      for (int i = 0; i < recordsJson.length; i++) {
        final record = BusRecord.fromJson(jsonDecode(recordsJson[i]));
        if (record.busNo == widget.busNo) {
          final updatedRecord = BusRecord(
            busNo: record.busNo,
            routeName: record.routeName,
            driverName: record.driverName,
            entryTime: isEntry ? DateTime.now() : record.entryTime,
            exitTime: isEntry ? record.exitTime : DateTime.now(),
          );
          recordsJson[i] = jsonEncode(updatedRecord.toJson());
          found = true;
          break;
        }
      }

      if (!found) {
        final newRecord = BusRecord(
          busNo: widget.busNo,
          routeName: widget.routeName,
          driverName: widget.driverName,
          entryTime: DateTime.now(),
          exitTime: isEntry ? null : DateTime.now(),
        );
        recordsJson.add(jsonEncode(newRecord.toJson()));
      }

      await prefs.setStringList('bus_records', recordsJson);
    } catch (e) {
      print("Error saving time: $e");
    }
  }

  // Time format karne ka helper (e.g., 10:45 AM)
  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return "$hour:$minute $period";
  }

  void _startSimulation() {
    setState(() => _isMoving = true);

    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_currentPointIndex < _routePoints.length - 1) {
        setState(() {
          _currentPointIndex++;
          _currentBusPosition = _routePoints[_currentPointIndex];
          _mapController.move(_currentBusPosition, 16.0);
        });
      } else {
        timer.cancel();
        setState(() => _isMoving = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _routePoints.first,
              initialZoom: 14.0,
            ),
            children: [
              TileLayer(
                // Yeh URL bina API key ke chalega aur watermark nahi dega
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.cui_sahiwal_navigator',
              ),

              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 4.0,
                    color: Colors.blueAccent.withValues(alpha: 0.7),
                  ),
                ],
              ),

              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentBusPosition,
                    width: 60,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blueAccent,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                        boxShadow: [
                          BoxShadow(color: Colors.blueAccent.withValues(alpha: 0.5), blurRadius: 20, spreadRadius: 5),
                        ],
                      ),
                      child: const Icon(Icons.directions_bus, color: Colors.white, size: 30),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // 2. TOP BAR
          Positioned(
            top: 50, left: 20, right: 20,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: _glassDecoration(),
                        child: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                        decoration: _glassDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tracking: ${widget.busNo}', style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                            Text('Route: ${widget.routeName}', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. ENTRY/EXIT STATUS & QR SCAN BUTTON
          Positioned(
            bottom: 120, left: 20, right: 20,
            child: Column(
              children: [
                // Entry/Exit Time Display
                if (_entryTime != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.login, color: Colors.greenAccent, size: 16),
                        const SizedBox(width: 8),
                        Text('Entry: $_entryTime', style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 13)),
                        if (_exitTime != null) ...[
                          const SizedBox(width: 15),
                          const Icon(Icons.logout, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 8),
                          Text('Exit: $_exitTime', style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 13)),
                        ],
                      ],
                    ),
                  ),

                // QR Scan Button
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _hasEntered ? Colors.redAccent : Colors.greenAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: Icon(_hasEntered ? Icons.logout : Icons.qr_code_scanner, color: Colors.black),
                    label: Text(
                      _hasEntered ? 'Scan QR for Exit' : 'Scan QR for Entry',
                      style: GoogleFonts.poppins(color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                    onPressed: () async {
                      final time = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QrScannerScreen(expectedBusNo: widget.busNo),
                        ),
                      );

                      if (time != null) {
                        await _saveTime(!_hasEntered);
                        await _loadSavedTimes(); // Status wapas load karein
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          // 4. BOTTOM INFO CARD
          Positioned(
            bottom: 30, left: 20, right: 20,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: _glassDecoration(),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blueAccent.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.access_time, color: Colors.blueAccent, size: 28),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isMoving ? 'Bus is on the way' : 'Bus Arrived',
                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isMoving ? 'Estimated arrival: ${(_routePoints.length - _currentPointIndex) * 2} mins' : 'Bus is at the campus now.',
                              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: const Color(0xFF0F172A).withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 5))],
    );
  }
}