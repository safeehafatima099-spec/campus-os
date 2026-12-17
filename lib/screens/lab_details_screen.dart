import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LabDetailsScreen extends StatefulWidget {
  final int initialLabIndex; // Kis lab par pehle click hua tha

  const LabDetailsScreen({super.key, this.initialLabIndex = 0});

  @override
  State<LabDetailsScreen> createState() => _LabDetailsScreenState();
}

class _LabDetailsScreenState extends State<LabDetailsScreen> {
  late int _selectedLabIndex;

  // ==========================================
  // SAARE 12 LABS KA DATA (Aapke screenshots ke mutabiq)
  // ==========================================
  final List<Map<String, dynamic>> _labs = const [
    {
      'name': 'Clab-1',
      'location': 'C Block 1st Floor',
      'attendant': 'Mr. Khan Shabir',
      'mobile': '03004083616',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-2',
      'location': 'C Block 1st Floor',
      'attendant': 'Mr. Jawad',
      'mobile': '03057351584',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-3',
      'location': 'C Block 1st Floor',
      'attendant': 'Mr. Nadeem Akhtar',
      'mobile': '03006937881',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-4',
      'location': 'C Block 1st Floor',
      'attendant': 'Mr. Wasim Akram',
      'mobile': '03088371674',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-5',
      'location': 'C Block 2nd Floor',
      'attendant': 'Mr. M. Kaleem',
      'mobile': '03441620786',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-6',
      'location': 'C Block 2nd Floor',
      'attendant': 'Mr. Sajjad',
      'mobile': '03003784327',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-7',
      'location': 'C Block 2nd Floor',
      'attendant': 'Mr. Mubeen Lodhi',
      'mobile': '03063977109',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-8',
      'location': 'C Block 2nd Floor',
      'attendant': 'Mr. Ashraf Zia',
      'mobile': '03457837544',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-9',
      'location': 'A Block Ground Floor',
      'attendant': 'Mr. Salman',
      'mobile': '03017994428',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-10',
      'location': 'A Block Ground Floor',
      'attendant': 'Mr. Ghulam Shabir',
      'mobile': '03048290567',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-11',
      'location': 'A Block 1st Floor',
      'attendant': 'Mr. Khalid Nawaz',
      'mobile': '03016859658',
      'image': 'assets/labs.jpg',
    },
    {
      'name': 'Clab-12',
      'location': 'A Block 1st Floor',
      'attendant': 'Mr. Nadeem Akhtar',
      'mobile': '03040447147',
      'image': 'assets/labs.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedLabIndex = widget.initialLabIndex;
  }

  @override
  Widget build(BuildContext context) {
    final currentLab = _labs[_selectedLabIndex];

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
          'LAB\'S',
          style: GoogleFonts.poppins(color: Colors.blueAccent, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Page Heading
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'CUI Sahiwal',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),

            // 2. HORIZONTAL TABS (Clab-1 se Clab-12)
            SizedBox(
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: _labs.length,
                itemBuilder: (context, index) {
                  final isSelected = _selectedLabIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedLabIndex = index;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.blueAccent : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          _labs[index]['name'],
                          style: GoogleFonts.poppins(
                            color: isSelected ? Colors.white : Colors.white70,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 25),

            // 3. MAIN LAB CARD (Selected lab ki details)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                ),
                child: Column(
                  children: [
                    // Lab Image
                    Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.blueAccent, width: 3),
                        boxShadow: [
                          BoxShadow(color: Colors.blueAccent.withValues(alpha: 0.3), blurRadius: 20, spreadRadius: 5),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          currentLab['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.blueGrey,
                              child: const Icon(Icons.computer, color: Colors.white, size: 50),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Lab Name
                    Text(
                      currentLab['name'],
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    // Location Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 5),
                          Text(
                            currentLab['location'],
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                    Divider(color: Colors.white.withValues(alpha: 0.1)),
                    const SizedBox(height: 20),

                    // Attendant Info
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person, color: Colors.blueAccent, size: 24),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Attendant', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
                            Text(currentLab['attendant'], style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // Mobile Info
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.greenAccent.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.phone, color: Colors.greenAccent, size: 24),
                        ),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mobile', style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12)),
                            Text(currentLab['mobile'], style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // CONNECT Button
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blueAccent,
                          side: const BorderSide(color: Colors.blueAccent, width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        ),
                        icon: const Icon(Icons.phone_in_talk),
                        label: Text(
                          'CONNECT',
                          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                        ),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Calling ${currentLab['attendant']}...')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}