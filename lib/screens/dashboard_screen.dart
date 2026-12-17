import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'map_screen.dart';
import 'timetable_screen.dart';
import 'profile_screen.dart';
import 'transport_screen.dart';
import 'explore_screen.dart';
import 'ai_chatbot_overlay.dart';
import 'notification_screen.dart';

// --- NAYI SCREENS KE IMPORTS (Folder structure ke hisaab se) ---
import 'gpa_calculator/gpa_calculator_screen.dart';
import 'issue_reporting/issue_reporting_dashboard_screen.dart';
import 'library/library_system_screen.dart';
import '../services/notification_service.dart';

class DashboardScreen extends StatefulWidget {
  final String studentName;
  final String rollNo;

  const DashboardScreen({
    super.key,
    required this.studentName,
    required this.rollNo,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool _isSidebarOpen = false;
  String _searchQuery = '';
  final NotificationService _notificationService = NotificationService();

  final List<Map<String, dynamic>> _modules = [
    {'title': 'Explore Campus', 'subtitle': 'Find blocks, labs & more', 'icon': Icons.explore_rounded, 'color': Colors.blue},
    {'title': 'Smart Transport', 'subtitle': 'Track campus buses', 'icon': Icons.directions_bus_rounded, 'color': Colors.green},
    {'title': 'Smart Library', 'subtitle': 'Search books & journals', 'icon': Icons.menu_book_rounded, 'color': Colors.purple},
    {'title': 'GPA Calculator', 'subtitle': 'Calculate your grade', 'icon': Icons.calculate_rounded, 'color': Colors.orange},
    {'title': 'Issue Reporting', 'subtitle': 'Report a problem', 'icon': Icons.report_problem_rounded, 'color': Colors.redAccent},
    {'title': 'Class Timetable', 'subtitle': 'Check your schedule', 'icon': Icons.calendar_month_rounded, 'color': Colors.teal},
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 800;

    final List<Map<String, dynamic>> navItems = [
      {'icon': Icons.home_rounded, 'label': 'Home'},
      {'icon': Icons.map_outlined, 'label': 'Map'},
      {'icon': Icons.explore_outlined, 'label': 'Explore'},
      {'icon': Icons.directions_bus_outlined, 'label': 'Transport'},
      {'icon': Icons.person_outline, 'label': 'Profile'},
    ];

    final filteredModules = _modules.where((module) {
      return module['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
          module['subtitle'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/campus_building.png', fit: BoxFit.cover)),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),

          // --- MAIN CONTENT ---
          if (_currentIndex == 1)
            MapScreen(onBack: () { setState(() { _currentIndex = 0; }); })
          else if (_currentIndex == 2)
            ExploreScreen()
          else
            SafeArea(
              child: Padding(
                padding: EdgeInsets.all(isDesktop ? 20 : 20),
                child: Column(
                  children: [
                    // HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _isSidebarOpen = true),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: _glassDecoration(),
                            child: const Icon(Icons.grid_view_rounded, color: Colors.white),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              height: 35, width: 35,
                              decoration: const BoxDecoration(shape: BoxShape.circle),
                              child: ClipOval(child: Image.asset('assets/cui_logo.png', fit: BoxFit.cover)),
                            ),
                            const SizedBox(width: 10),
                            Text('CampusOS', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                          ],
                        ),

                        // NOTIFICATION ICON WITH BADGE
                        GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationScreen()));
                          },
                          child: StreamBuilder<int>(
                            stream: _notificationService.getUnreadCount(),
                            builder: (context, snapshot) {
                              int unreadCount = snapshot.data ?? 0;
                              return Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: _glassDecoration(),
                                    child: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                                  ),
                                  if (unreadCount > 0)
                                    Positioned(
                                      right: -2, top: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                                        child: Center(
                                          child: Text(unreadCount.toString(), style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 130),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hi, ${widget.studentName}!', style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                            Text('Good morning', style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70)),
                            const SizedBox(height: 25),

                            // SEARCH BAR
                            Container(
                              decoration: _glassDecoration(),
                              child: TextField(
                                onChanged: (value) => setState(() => _searchQuery = value),
                                style: GoogleFonts.poppins(color: Colors.white),
                                decoration: InputDecoration(
                                  hintText: 'Search services...',
                                  hintStyle: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                                  prefixIcon: const Icon(Icons.search, color: Colors.white70),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                                ),
                              ),
                            ),
                            const SizedBox(height: 25),

                            // WELCOME BANNER
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: _glassDecoration(),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Welcome!', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                        const SizedBox(height: 5),
                                        Text("Let's navigate your campus.", style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                                      ],
                                    ),
                                  ),
                                  Icon(Icons.school_rounded, size: 60, color: Colors.white.withValues(alpha: 0.2)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 25),

                            // ONGOING SERVICES GRID
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Ongoing Services', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                                Text('View all', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white70)),
                              ],
                            ),
                            const SizedBox(height: 15),

                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: isDesktop ? 300 : 350,
                                crossAxisSpacing: 15,
                                mainAxisSpacing: 15,
                                childAspectRatio: 1.4,
                              ),
                              itemCount: filteredModules.length,
                              itemBuilder: (context, index) => _buildModuleCard(filteredModules[index]),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // BOTTOM NAV BAR
          if (_currentIndex != 1 && _currentIndex != 4)
            Positioned(
              bottom: 10, left: 0, right: 0,
              child: _buildFuturisticBottomNavBar(navItems),
            ),

          // SIDEBAR OVERLAY
          if (_isSidebarOpen)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isSidebarOpen = false),
                child: Container(color: Colors.black.withValues(alpha: 0.5)),
              ),
            ),

          // SIDEBAR
          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            top: 0, bottom: 0,
            left: _isSidebarOpen ? 0 : -300,
            child: Container(
              width: 260,
              decoration: const BoxDecoration(color: Color(0xFF0F172A), border: Border(right: BorderSide(color: Colors.white24, width: 1))),
              child: _buildSidebar(),
            ),
          ),

          // AI CHATBOT
          const AIChatBotOverlay(),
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

  Widget _buildSidebar() {
    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(height: 40, width: 40, decoration: const BoxDecoration(shape: BoxShape.circle), child: ClipOval(child: Image.asset('assets/cui_logo.png'))),
              const SizedBox(width: 10),
              Text('CampusOS', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 40),
          _buildSidebarItem(Icons.grid_view_rounded, 'Dashboard', isActive: _currentIndex == 0, onTap: () { setState(() { _isSidebarOpen = false; _currentIndex = 0; }); }),
          _buildSidebarItem(Icons.map_rounded, 'Navigation', isActive: _currentIndex == 1, onTap: () { setState(() { _isSidebarOpen = false; _currentIndex = 1; }); }),
          _buildSidebarItem(Icons.explore_rounded, 'Explore', isActive: _currentIndex == 2, onTap: () { setState(() { _isSidebarOpen = false; _currentIndex = 2; }); }),
          _buildSidebarItem(Icons.directions_bus_rounded, 'Transport'),
          _buildSidebarItem(Icons.menu_book_rounded, 'Library'),
          _buildSidebarItem(Icons.auto_awesome_rounded, 'AI Assistant'),
          _buildSidebarItem(Icons.report_problem_rounded, 'Reporting'),
          const Spacer(),
          _buildSidebarItem(Icons.logout_rounded, 'Logout', isLogout: true),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(IconData icon, String title, {bool isActive = false, bool isLogout = false, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: isActive ? BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)) : null,
      child: ListTile(
        leading: Icon(icon, color: isLogout ? Colors.redAccent : (isActive ? Colors.white : Colors.white70)),
        title: Text(title, style: GoogleFonts.poppins(color: isLogout ? Colors.redAccent : (isActive ? Colors.white : Colors.white70), fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
        onTap: onTap ?? () => setState(() => _isSidebarOpen = false),
      ),
    );
  }

  // --- MODULE CARD (CONNECTED TO NEW SCREENS) ---
  Widget _buildModuleCard(Map<String, dynamic> module) {
    Color cardColor = module['color'];

    return GestureDetector(
      onTap: () {
        // 1. Explore Campus
        if (module['title'] == 'Explore Campus') {
          setState(() { _currentIndex = 2; });
        }
        // 2. Smart Transport
        else if (module['title'] == 'Smart Transport') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TransportScreen()));
        }
        // 3. Class Timetable
        else if (module['title'] == 'Class Timetable') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TimetableScreen(rollNo: widget.rollNo)));
        }
        // 4. Smart Library (NAYA)
        // 4. Smart Library (NAYA)
        else if (module['title'] == 'Smart Library') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LibrarySystemScreen(
                rollNo: widget.rollNo,
                studentName: widget.studentName,
              ),
            ),
          );
        }
        // 5. GPA Calculator (NAYA)
        else if (module['title'] == 'GPA Calculator') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => GpaCalculatorScreen(rollNo: widget.rollNo, studentName: widget.studentName)));
        }
        // 6. Issue Reporting (NAYA)
        else if (module['title'] == 'Issue Reporting') {
          Navigator.push(context, MaterialPageRoute(builder: (_) => IssueReportingDashboardScreen(studentName: widget.studentName, rollNo: widget.rollNo)));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: cardColor.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                  child: Icon(module['icon'], color: cardColor, size: 24),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 14),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(module['title'], style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
                Text(module['subtitle'], style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- FUTURISTIC BOTTOM NAVIGATION BAR ---
  Widget _buildFuturisticBottomNavBar(List<Map<String, dynamic>> navItems) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double barWidth = screenWidth - 40;
    final double itemWidth = barWidth / 5;

    return SizedBox(
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            height: 75,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                child: Row(
                  children: List.generate(navItems.length, (index) {
                    return Expanded(
                      child: _buildNavItem(
                        navItems[index]['icon'],
                        navItems[index]['label'],
                        index,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),

          AnimatedPositioned(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            left: 20 + (itemWidth * _currentIndex) + (itemWidth / 2) - 30,
            bottom: 60,
            child: Container(
              height: 55,
              width: 55,
              decoration: BoxDecoration(
                color: const Color(0xFFE2F1E8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withValues(alpha: 0.8), width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF90EE90).withValues(alpha: 0.6),
                    blurRadius: 20,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: Icon(
                navItems[_currentIndex]['icon'],
                color: Colors.black87,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () {
        if (index == 4) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(rollNo: widget.rollNo, onBack: () => Navigator.pop(context))));
        }
        else if (index == 3) {
          Navigator.push(context, MaterialPageRoute(builder: (_) => TransportScreen()));
        }
        else {
          setState(() { _currentIndex = index; });
        }
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.transparent : Colors.white54,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
              color: isActive ? Colors.white : Colors.white54,
            ),
          ),
        ],
      ),
    );
  }
}