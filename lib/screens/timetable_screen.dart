import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/services.dart' show rootBundle;

class TimetableScreen extends StatefulWidget {
  final String rollNo;
  const TimetableScreen({super.key, required this.rollNo});

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  String _selectedCategory = 'Student';
  String _selectedSection = 'FA24-BCS-5-A';
  String _selectedDay = 'Monday';

  final List<String> _categories = ['Student', 'Teacher', 'All'];
  final List<String> _days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];

  // Data store karne ke liye
  Map<String, Map<String, List<Map<String, String>>>> _allData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData(); // Pehli dfa data load karein
  }

  // --- DATA LOAD KARNE KA FUNCTION ---
  Future<void> _loadData() async {
    setState(() => _isLoading = true); // Update dabane par loader ghoomega

    try {
      // Text file parhein
      final String rawData = await rootBundle.loadString('assets/timetable.txt');
      final lines = rawData.split('\n');

      Map<String, Map<String, List<Map<String, String>>>> parsedData = {};
      String currentSection = '';

      for (var line in lines) {
        line = line.trim();
        if (line.isEmpty) continue;

        // Agar line mein '|' nahi hai, toh yeh Section ka naam hai
        if (!line.contains('|')) {
          currentSection = line;
          parsedData[currentSection] = {};
          continue;
        }

        // Agar '|' hai, toh yeh class hai (Format: Day | Time | Subject | Teacher | Room)
        if (currentSection.isNotEmpty) {
          final parts = line.split('|');
          if (parts.length >= 5) {
            String day = parts[0].trim();
            String time = parts[1].trim();
            String subject = parts[2].trim();
            String teacher = parts[3].trim();
            String room = parts[4].trim();

            if (parsedData[currentSection]![day] == null) {
              parsedData[currentSection]![day] = [];
            }
            parsedData[currentSection]![day]!.add({
              'time': time,
              'subject': subject,
              'teacher': teacher,
              'room': room,
            });
          }
        }
      }

      // Data save karein
      setState(() {
        _allData = parsedData;
        if (parsedData.isNotEmpty && !parsedData.containsKey(_selectedSection)) {
          _selectedSection = parsedData.keys.first;
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading file: $e'), backgroundColor: Colors.red),
      );
    }
  }

  // Share Button
  void _shareTimetable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Timetable shared successfully!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current Day Classes nikalne ka logic
    List<Map<String, String>> currentClasses = [];
    if (!_isLoading && _allData.containsKey(_selectedSection)) {
      currentClasses = _allData[_selectedSection]![_selectedDay] ?? [];
    }

    return Scaffold(
      body: Stack(
        children: [
          // Background
          Positioned.fill(child: Image.asset('assets/campus_building.png', fit: BoxFit.cover)),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.6)),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // --- 1. HEADER (Back, Title, Share, UPDATE) ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Row(
                    children: [
                      IconButton(icon: const Icon(Icons.arrow_back, color: Colors.white), onPressed: () => Navigator.pop(context)),
                      Expanded(child: Text('Timetable', textAlign: TextAlign.center, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))),
                      IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _shareTimetable),
                      // UPDATE BUTTON (Isko dabane par _loadData chalega)
                      IconButton(
                        icon: const Icon(Icons.update, color: Colors.white),
                        onPressed: _loadData,
                      ),
                    ],
                  ),
                ),

                // --- 2. FILTER BAR (Category & Section) ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withValues(alpha: 0.3))),
                  child: Row(
                    children: [
                      // Category (Width kam)
                      SizedBox(
                        width: 90,
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCategory, isExpanded: true, dropdownColor: const Color(0xFF0F172A), style: GoogleFonts.poppins(color: Colors.white, fontSize: 13), icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                            items: _categories.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (v) => setState(() => _selectedCategory = v!),
                          ),
                        ),
                      ),
                      Container(height: 25, width: 1, color: Colors.white.withValues(alpha: 0.3)),
                      const SizedBox(width: 10),
                      // Section Dropdown
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedSection, isExpanded: true, dropdownColor: const Color(0xFF0F172A), style: GoogleFonts.poppins(color: Colors.white, fontSize: 13), icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                            items: _allData.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (v) => setState(() => _selectedSection = v!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // --- 3. DAYS TABS ---
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _days.length,
                    itemBuilder: (context, index) {
                      String day = _days[index];
                      bool isSelected = _selectedDay == day;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedDay = day),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(color: isSelected ? const Color(0xFF2563EB) : Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white.withValues(alpha: 0.2))),
                          child: Center(child: Text(day, style: GoogleFonts.poppins(color: Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 20),

                // --- 4. CLASS LIST ---
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator(color: Colors.white)) // Loader jab update dabayein
                      : currentClasses.isEmpty
                      ? Center(child: Text('No classes on $_selectedDay.', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16)))
                      : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: currentClasses.map((c) => _buildClassCard(c)).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Class Card Widget
  Widget _buildClassCard(Map<String, String> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.white.withValues(alpha: 0.2))),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF2563EB).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                const Icon(Icons.access_time, color: Color(0xFF2563EB), size: 20),
                const SizedBox(height: 5),
                Text(data['time']!, style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              ],
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data['subject']!, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Row(children: [const Icon(Icons.person, color: Colors.white54, size: 14), const SizedBox(width: 5), Text(data['teacher']!, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]),
                const SizedBox(height: 2),
                Row(children: [const Icon(Icons.location_on, color: Colors.white54, size: 14), const SizedBox(width: 5), Text(data['room']!, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12))]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}