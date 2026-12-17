import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BlockDetailsScreen extends StatelessWidget {
  final String blockName;
  final List<dynamic> floors;

   BlockDetailsScreen({super.key, required this.blockName, required this.floors});

  // ==========================================
  // 1. A BLOCK DATA
  // ==========================================
  final List<Map<String, dynamic>> _aGroundFloorRooms = [
    {'name': 'A-1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'A-2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'Library', 'icon': Icons.menu_book, 'color': Colors.orange},
    {'name': 'Admin Office', 'icon': Icons.admin_panel_settings, 'color': Colors.purple},
    {'name': 'C Lab 9', 'icon': Icons.computer, 'color': Colors.redAccent},
    {'name': 'C Lab 10', 'icon': Icons.computer, 'color': Colors.blueAccent},
    {'name': 'Conference Room', 'icon': Icons.meeting_room, 'color': Colors.teal},
    {'name': 'First Aid', 'icon': Icons.local_hospital, 'color': Colors.red},
    {'name': 'Badminton Court', 'icon': Icons.sports_tennis, 'color': Colors.indigo},
    {'name': 'Office of Mechanical Engineering', 'icon': Icons.engineering, 'color': Colors.cyan},
    {'name': 'HOD Office (Mechanical)', 'icon': Icons.person, 'color': Colors.pink},
    {'name': 'Mechanics of Material Lab', 'icon': Icons.science, 'color': Colors.deepOrange},
    {'name': 'Thermodynamic and Engine Lab', 'icon': Icons.local_fire_department, 'color': Colors.orangeAccent},
    {'name': 'Engineering Mechanics Lab', 'icon': Icons.settings, 'color': Colors.lightBlue},
    {'name': 'Server Room', 'icon': Icons.dns, 'color': Colors.redAccent},
    {'name': 'IT Department Office', 'icon': Icons.computer, 'color': Colors.blue},
    {'name': 'Admin Office (2)', 'icon': Icons.admin_panel_settings, 'color': Colors.purpleAccent},
    {'name': 'Registration Office (HR)', 'icon': Icons.group, 'color': Colors.pinkAccent},
  ];
  final List<Map<String, dynamic>> _aFirstFloorRooms = [
    {'name': 'Junaid Zaidi Auditorium', 'icon': Icons.event, 'color': Colors.blue},
    {'name': 'A-1.1', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'A-1.2', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'A-1.3', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'Physics Lab', 'icon': Icons.science, 'color': Colors.redAccent},
    {'name': 'C Lab 11', 'icon': Icons.computer, 'color': Colors.blueAccent},
    {'name': 'C Lab 12', 'icon': Icons.computer, 'color': Colors.greenAccent},
    {'name': 'Heat and Mass Transfer Lab', 'icon': Icons.local_fire_department, 'color': Colors.orange},
    {'name': 'Refrigeration and Conduction Lab', 'icon': Icons.ac_unit, 'color': Colors.lightBlue},
    {'name': 'Reception Section and Fee Challan', 'icon': Icons.receipt, 'color': Colors.red},
    {'name': 'Purchase and Store Deptt.', 'icon': Icons.shopping_cart, 'color': Colors.cyan},
    {'name': 'Treasure Office', 'icon': Icons.shopping_cart_checkout, 'color': Colors.green},
    {'name': 'Mechanics and Machine Lab', 'icon': Icons.settings, 'color': Colors.deepOrange},
    {'name': 'Fluid Mechanics Lab', 'icon': Icons.water_drop, 'color': Colors.blue},
    {'name': 'Instrumentation and Control Lab', 'icon': Icons.electrical_services, 'color': Colors.redAccent},
  ];
  final List<Map<String, dynamic>> _aSecondFloorRooms = [
    {'name': 'A-2.1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'A-2.2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'A-2.3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'A-2.4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'A-2.5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'A-2.6', 'icon': Icons.meeting_room, 'color': Colors.blueAccent},
    {'name': 'A-2.7', 'icon': Icons.meeting_room, 'color': Colors.greenAccent},
    {'name': 'C Lab 13', 'icon': Icons.computer, 'color': Colors.orange},
    {'name': 'DLD Lab', 'icon': Icons.developer_board, 'color': Colors.purple},
    {'name': 'Networking Lab', 'icon': Icons.router, 'color': Colors.red},
    {'name': 'Power Electronics Lab', 'icon': Icons.electrical_services, 'color': Colors.blue},
    {'name': 'Circuits and Electronics Lab', 'icon': Icons.settings_input_component, 'color': Colors.green},
    {'name': 'DCO Office of Electrical Engineering', 'icon': Icons.engineering, 'color': Colors.deepOrange},
  ];

  // ==========================================
  // 2. B BLOCK DATA
  // ==========================================
  final List<Map<String, dynamic>> _bGroundFloorRooms = [
    {'name': 'B-1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'B-2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'B-3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'B-4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'B-5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'B-6', 'icon': Icons.meeting_room, 'color': Colors.blueAccent},
    {'name': 'B-7', 'icon': Icons.meeting_room, 'color': Colors.greenAccent},
    {'name': 'B-8', 'icon': Icons.meeting_room, 'color': Colors.orangeAccent},
    {'name': 'B-9', 'icon': Icons.meeting_room, 'color': Colors.deepPurple},
    {'name': 'B-10', 'icon': Icons.meeting_room, 'color': Colors.pink},
    {'name': 'B-11', 'icon': Icons.meeting_room, 'color': Colors.cyan},
    {'name': 'B-12', 'icon': Icons.meeting_room, 'color': Colors.teal},
    {'name': 'B-13', 'icon': Icons.meeting_room, 'color': Colors.amber},
    {'name': 'B-14', 'icon': Icons.meeting_room, 'color': Colors.indigo},
    {'name': 'C Lab 14', 'icon': Icons.computer, 'color': Colors.red},
    {'name': 'Faculty Offices', 'icon': Icons.business, 'color': Colors.blue},
    {'name': 'HOD of Management Science', 'icon': Icons.person, 'color': Colors.green},
    {'name': 'Seminar Room', 'icon': Icons.groups, 'color': Colors.orange},
  ];

  // ==========================================
  // 3. C BLOCK DATA
  // ==========================================
  final List<Map<String, dynamic>> _cGroundFloorRooms = [
    {'name': 'C-1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'C-2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'C-3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'C-4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'C-5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'HOD office of Computer Science', 'icon': Icons.person, 'color': Colors.blueAccent},
    {'name': 'HOD office of Bio-Science', 'icon': Icons.person, 'color': Colors.greenAccent},
    {'name': 'Faculty offices', 'icon': Icons.business, 'color': Colors.orangeAccent},
    {'name': 'DCO office of Computer Science', 'icon': Icons.admin_panel_settings, 'color': Colors.deepPurple},
    {'name': 'HOD office of Mathematics', 'icon': Icons.person, 'color': Colors.red},
  ];
  final List<Map<String, dynamic>> _cFirstFloorRooms = [
    {'name': 'C-1.1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'C-1.2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'C-1.3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'C-1.4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'C-1.5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'C-1.6', 'icon': Icons.meeting_room, 'color': Colors.blueAccent},
    {'name': 'C-1.7', 'icon': Icons.meeting_room, 'color': Colors.greenAccent},
    {'name': 'C Lab 1', 'icon': Icons.computer, 'color': Colors.orangeAccent},
    {'name': 'C Lab 2', 'icon': Icons.computer, 'color': Colors.deepPurple},
    {'name': 'C Lab 3', 'icon': Icons.computer, 'color': Colors.red},
    {'name': 'C Lab 4', 'icon': Icons.computer, 'color': Colors.cyan},
    {'name': 'Girls Common Room', 'icon': Icons.woman, 'color': Colors.pink},
    {'name': 'Research center', 'icon': Icons.search, 'color': Colors.orange},
    {'name': 'Conference Room', 'icon': Icons.groups, 'color': Colors.blue},
    {'name': 'IT office', 'icon': Icons.computer, 'color': Colors.redAccent},
  ];
  final List<Map<String, dynamic>> _cSecondFloorRooms = [
    {'name': 'C-2.1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'C-2.2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'C-2.3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'C-2.4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'C-2.5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'FYP-SE Lab', 'icon': Icons.computer, 'color': Colors.blueAccent},
    {'name': 'C Lab 5', 'icon': Icons.computer, 'color': Colors.greenAccent},
    {'name': 'C Lab 6', 'icon': Icons.computer, 'color': Colors.orangeAccent},
    {'name': 'C Lab 7', 'icon': Icons.computer, 'color': Colors.deepPurple},
    {'name': 'C Lab 8', 'icon': Icons.computer, 'color': Colors.red},
  ];

  // ==========================================
  // 4. D BLOCK DATA
  // ==========================================
  final List<Map<String, dynamic>> _dGroundFloorRooms = [
    {'name': 'D-1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'D-2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'D-3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'D-4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'D-5', 'icon': Icons.meeting_room, 'color': Colors.redAccent},
    {'name': 'D-6', 'icon': Icons.meeting_room, 'color': Colors.blueAccent},
    {'name': 'D-7', 'icon': Icons.meeting_room, 'color': Colors.greenAccent},
    {'name': 'D-8', 'icon': Icons.meeting_room, 'color': Colors.orangeAccent},
    {'name': 'D-9', 'icon': Icons.meeting_room, 'color': Colors.deepPurple},
    {'name': 'Nutrition Lab', 'icon': Icons.science, 'color': Colors.red},
    {'name': 'Food Processing Lab', 'icon': Icons.science, 'color': Colors.cyan},
    {'name': 'Faculty offices', 'icon': Icons.business, 'color': Colors.orange},
    {'name': 'Seminar Room', 'icon': Icons.groups, 'color': Colors.pink},
    {'name': 'Store Room', 'icon': Icons.store, 'color': Colors.indigo},
  ];
  final List<Map<String, dynamic>> _dFirstFloorRooms = [
    {'name': 'Faculty Offices 1', 'icon': Icons.business, 'color': Colors.blue},
    {'name': 'Faculty Offices 2', 'icon': Icons.business, 'color': Colors.green},
  ];

  // ==========================================
  // 5. W BLOCK DATA
  // ==========================================
  final List<Map<String, dynamic>> _wGroundFloorRooms = [
    {'name': 'Project Lab', 'icon': Icons.group, 'color': Colors.blue},
    {'name': 'Machine Shop', 'icon': Icons.precision_manufacturing, 'color': Colors.green},
    {'name': 'Fitting Shop', 'icon': Icons.precision_manufacturing, 'color': Colors.orange},
    {'name': 'CNC Lab', 'icon': Icons.precision_manufacturing, 'color': Colors.purple},
    {'name': 'UTM Lab', 'icon': Icons.precision_manufacturing, 'color': Colors.redAccent},
    {'name': 'Geotechnical Lab', 'icon': Icons.precision_manufacturing, 'color': Colors.blueAccent},
  ];
  final List<Map<String, dynamic>> _wFirstFloorRooms = [
    {'name': 'W-1', 'icon': Icons.meeting_room, 'color': Colors.blue},
    {'name': 'W-2', 'icon': Icons.meeting_room, 'color': Colors.green},
    {'name': 'W-3', 'icon': Icons.meeting_room, 'color': Colors.orange},
    {'name': 'W-4', 'icon': Icons.meeting_room, 'color': Colors.purple},
    {'name': 'Store Room', 'icon': Icons.store, 'color': Colors.redAccent},
  ];
  final List<Map<String, dynamic>> _wSecondFloorRooms = [
    {'name': 'Carpentry Shop', 'icon': Icons.precision_manufacturing, 'color': Colors.blue},
    {'name': 'Water supply engineering laboratory', 'icon': Icons.science, 'color': Colors.green},
    {'name': 'Fluid mechanics laboratory', 'icon': Icons.science, 'color': Colors.orange},
    {'name': 'Mechanics of solids laboratory', 'icon': Icons.science, 'color': Colors.purple},
    {'name': 'Engineering mechanics laboratory', 'icon': Icons.science, 'color': Colors.redAccent},
  ];

  // ==========================================
  // 6. ADMISSION BLOCK
  // ==========================================
  final List<Map<String, dynamic>> _admissionGroundFloorRooms = [
    {'name': 'Admissions & Information Desk', 'icon': Icons.info, 'color': Colors.blue},
    {'name': 'Fee & Challan Clearance Desk', 'icon': Icons.receipt, 'color': Colors.green},
    {'name': 'Transport & Bus Pass Cell', 'icon': Icons.directions_bus, 'color': Colors.orange},
    {'name': 'Scholarships & Financial Aid (EHSAAS / HEC)', 'icon': Icons.attach_money, 'color': Colors.purple},
    {'name': 'Student Affairs & Registrar Office', 'icon': Icons.group, 'color': Colors.redAccent},
  ];

  // ==========================================
  // 7. CAFETERIA
  // ==========================================
  final List<Map<String, dynamic>> _cafeteriaGroundFloorRooms = [
    {'name': 'Main Dining Hall & Refreshments', 'icon': Icons.restaurant, 'color': Colors.blue},
    {'name': 'Fast Food & Snack Bar', 'icon': Icons.fastfood, 'color': Colors.green},
    {'name': 'Tea & Coffee Corner', 'icon': Icons.coffee, 'color': Colors.orange},
    {'name': 'Juice & Ice Cream Stall', 'icon': Icons.icecream, 'color': Colors.purple},
    {'name': 'Executive Faculty Dining Lounge', 'icon': Icons.restaurant_menu, 'color': Colors.redAccent},
  ];

  @override
  Widget build(BuildContext context) {
    if (blockName.toUpperCase() == 'MOSQUE') {
      return _buildMosqueScreen(context); // Context pass kiya
    }

    return Scaffold(
      backgroundColor: const Color(0xFF050A15),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          blockName.toUpperCase(),
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () {}),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: floors.length,
        itemBuilder: (context, index) {
          final floor = floors[index];
          List<Map<String, dynamic>> rooms = [];

          if (blockName.toUpperCase() == 'A BLOCK') {
            if (floor == 'Ground Floor') rooms = _aGroundFloorRooms;
            else if (floor == '1st Floor') rooms = _aFirstFloorRooms;
            else if (floor == '2nd Floor') rooms = _aSecondFloorRooms;
          } else if (blockName.toUpperCase() == 'B BLOCK') {
            if (floor == 'Ground Floor') rooms = _bGroundFloorRooms;
          } else if (blockName.toUpperCase() == 'C BLOCK') {
            if (floor == 'Ground Floor') rooms = _cGroundFloorRooms;
            else if (floor == '1st Floor') rooms = _cFirstFloorRooms;
            else if (floor == '2nd Floor') rooms = _cSecondFloorRooms;
          } else if (blockName.toUpperCase() == 'D BLOCK') {
            if (floor == 'Ground Floor') rooms = _dGroundFloorRooms;
            else if (floor == '1st Floor') rooms = _dFirstFloorRooms;
          } else if (blockName.toUpperCase() == 'W BLOCK') {
            if (floor == 'Ground Floor') rooms = _wGroundFloorRooms;
            else if (floor == '1st Floor') rooms = _wFirstFloorRooms;
            else if (floor == '2nd Floor') rooms = _wSecondFloorRooms;
          } else if (blockName.toUpperCase() == 'ADMISSION BLOCK') {
            if (floor == 'Ground Floor') rooms = _admissionGroundFloorRooms;
          } else if (blockName.toUpperCase() == 'CAFETERIA') {
            if (floor == 'Ground Floor') rooms = _cafeteriaGroundFloorRooms;
          }

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)), // Fixed
            ),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: Colors.blueAccent,
                collapsedIconColor: Colors.white54,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blueAccent.withValues(alpha: 0.15), // Fixed
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.layers, color: Colors.blueAccent, size: 20),
                ),
                title: Text(
                  floor,
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                ),
                children: [
                  if (rooms.isNotEmpty)
                    ...rooms.map((room) => _buildRoomItem(context, room)).toList() // Context pass kiya
                  else
                    Padding(
                      padding: const EdgeInsets.all(15.0),
                      child: Text(
                        'Rooms for $floor will be updated soon.',
                        style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMosqueScreen(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050A15),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'MOSQUE',
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.3)), // Fixed
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.mosque, color: Colors.greenAccent, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Jama'at Prayer", style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('Schedule', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('CUI Sahiwal Campus Central Mosque', style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.2), // Fixed
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('TODAY', style: GoogleFonts.poppins(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 1.3,
                    children: [
                      _buildPrayerTile('Fajr', '04:50 AM'),
                      _buildPrayerTile('Dhuhur', '01:25 PM'),
                      _buildPrayerTile('Asr', '05:15 PM'),
                      _buildPrayerTile('Maghrib', '07:05 PM'),
                      _buildPrayerTile('Isha', '08:30 PM'),
                      _buildPrayerTile('Jummah', '01:45 PM', isHighlight: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildInfoCard(Icons.phone_iphone, 'Silence Phone Mode', 'Please keep your mobile phones on silent mode before entering the main hall.'),
            _buildInfoCard(Icons.star, 'Friday Jummah Khutbah', 'Jummah Speech starts at 01:15 PM followed by Jama\'at at 01:45 PM.'),
            _buildInfoCard(Icons.water_drop, 'Ablution & Facilities', 'Separate Wudu & Restroom facilities available for Brothers & Sisters.'),
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTile(String name, String time, {bool isHighlight = false}) {
    return Container(
      decoration: BoxDecoration(
        color: isHighlight ? Colors.greenAccent.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.05), // Fixed
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isHighlight ? Colors.greenAccent : Colors.white.withValues(alpha: 0.1)), // Fixed
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isHighlight ? Icons.mosque : Icons.access_time, color: isHighlight ? Colors.greenAccent : Colors.white54, size: 20),
          const SizedBox(height: 5),
          Text(name, style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 2),
          Text(time, style: GoogleFonts.poppins(color: isHighlight ? Colors.greenAccent : Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String title, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)), // Fixed
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.greenAccent.withValues(alpha: 0.1), // Fixed
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.greenAccent, size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(desc, style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomItem(BuildContext context, Map<String, dynamic> room) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05), // Fixed
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)), // Fixed
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: room['color'].withValues(alpha: 0.2), // Fixed
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(room['icon'], color: room['color'], size: 20),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              room['name'],
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
        ],
      ),
    );
  }
}