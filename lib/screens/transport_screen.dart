import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'bus_tracking_screen.dart'; // Import add karein
import 'qr_generator_screen.dart';

class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key});

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  String _searchQuery = '';

  final List<Map<String, dynamic>> _buses = [
    {'route': 'Okara', 'driver': 'Fayyaz Mehmood', 'busNo': 'SLJ-1024'},
    {'route': 'Okara', 'driver': 'Abdul Khaliq', 'busNo': 'SLG-1053'},
    {'route': 'Sahiwal', 'driver': 'M Iqbal Gill', 'busNo': 'SAK-035'},
    {'route': 'Depalpurr + Okara', 'driver': 'Ghulam Mustafa', 'busNo': 'SLJ-45'},
    {'route': 'Pakpattan Route 2', 'driver': 'Mujahid Ali', 'busNo': 'Unknown'},
    {'route': 'Sahiwal', 'driver': 'Sana Ullah', 'busNo': 'SLG-1056'},
    {'route': 'Kasowal + ChichaWattni', 'driver': 'Sadat Mand', 'busNo': 'SLJ-025'},
    {'route': 'Okara Route 3', 'driver': 'Muhammad Iqbal', 'busNo': 'Unknown'},
    {'route': 'Qaboola + Arifwala', 'driver': 'Haji Arshad Ali', 'busNo': 'SLI-1025'},
    {'route': 'ChichaWattni (Bus # SLJ-46)', 'driver': 'Abid Ali', 'busNo': 'Unknown'},
    {'route': 'Pakpattan Route 1', 'driver': 'Ijaz Ahmad', 'busNo': 'Unknown'},
    {'route': 'Okara Route 4', 'driver': 'Sana Ullah', 'busNo': 'Unknown'},
    {'route': 'Arifwala Route 2', 'driver': 'Fiaz Mehmood', 'busNo': 'Unknown'},
    {'route': 'Sahiwal', 'driver': 'Abid Ali', 'busNo': 'SLJ-44'},
    {'route': 'Sahiwal City (Shuttle Route 2)', 'driver': 'M. Iqbal Gill', 'busNo': 'SAK-035'},
    {'route': 'Harrappa City', 'driver': 'Fiyaz Mehmood', 'busNo': 'Unknown'},
    {'route': 'Sahiwal', 'driver': 'Abid Ali', 'busNo': 'SLJ-44'},
    {'route': 'Okara Route 2', 'driver': 'Haji Arshad Ali', 'busNo': 'Unknown'},
    {'route': 'Sahiwal (Shuttle Route 1)', 'driver': 'Naveed Ahmad', 'busNo': 'SLG-42'},
  ];

  @override
  Widget build(BuildContext context) {
    final filteredBuses = _buses.where((bus) {
      final q = _searchQuery.toLowerCase();
      return bus['route'].toString().toLowerCase().contains(q) ||
          bus['driver'].toString().toLowerCase().contains(q) ||
          bus['busNo'].toString().toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/campus_building.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: _glassDecoration(),
                          child: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 18),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Text(
                        'Transport Schedule',
                        style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                    decoration: _glassDecoration(),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.white),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                            style: GoogleFonts.poppins(color: Colors.indigo),
                            decoration: InputDecoration(
                              hintText: 'Search route or bus no...',
                              hintStyle: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredBuses.length,
                    itemBuilder: (context, index) {
                      final bus = filteredBuses[index];
                      return _buildBusCard(bus);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _glassDecoration() {
    return BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5)
    );
  }

  Widget _buildBusCard(Map<String, dynamic> bus) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: _glassDecoration(),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          iconColor: Colors.white,
          collapsedIconColor: Colors.white54,
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.directions_bus, color: Colors.greenAccent, size: 24),
          ),
          title: Text(
            bus['route'],
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Driver: ${bus['driver']}',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  'Bus No: ${bus['busNo']}',
                  style: GoogleFonts.poppins(
                    color: bus['busNo'] == 'Unknown' ? Colors.white38 : Colors.greenAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
              child: Column(
                children: [
                  Divider(color: Colors.white.withValues(alpha: 0.1)),
                  const SizedBox(height: 10),
                  _buildDetailRow(Icons.person, 'Driver', bus['driver']),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.confirmation_number, 'Bus Number', bus['busNo']),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.route, 'Route', bus['route']),
                  const SizedBox(height: 15),

                  // NAYA: Track Bus Live Button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.greenAccent,
                        side: const BorderSide(color: Colors.greenAccent),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.qr_code, color: Colors.greenAccent, size: 18),
                      label: Text('Show QR Code', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QrGeneratorScreen(
                              busNo: bus['busNo'],
                              routeName: bus['route'],
                              driverName: bus['driver'],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.gps_fixed, color: Colors.white, size: 18),
                      label: Text('Track Bus Live', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BusTrackingScreen(
                              routeName: bus['route'],
                              driverName: bus['driver'],
                              busNo: bus['busNo'],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.greenAccent, size: 16),
        const SizedBox(width: 10),
        Text('$label: ', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}