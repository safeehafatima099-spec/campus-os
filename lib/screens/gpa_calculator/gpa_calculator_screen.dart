import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/gpa_model.dart';
import '../../services/gpa_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';

class GpaCalculatorScreen extends StatefulWidget {
  final String rollNo;
  final String studentName;

  const GpaCalculatorScreen({
    super.key,
    required this.rollNo,
    required this.studentName,
  });

  @override
  State<GpaCalculatorScreen> createState() => _GpaCalculatorScreenState();
}

class _GpaCalculatorScreenState extends State<GpaCalculatorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Saved History
  List<SemesterResult> _history = [];
  bool _isLoading = true;

  // Active Semester State (for Semester GPA Calculator)
  String _activeSemesterName = 'Fall 2024';
  List<CourseSubject> _currentSubjects = [];

  // Active CGPA State (for Multi-semester CGPA Calculator)
  List<Map<String, dynamic>> _cgpaSemesters = [];

  // Active Grading Scale
  Map<String, double> _activeGradingScale = GpaService.instance.comsatsGradingScale;
  String _activeScaleName = 'COMSATS Official (4.0 Scale)';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeDefaultSubjects();
    _initializeDefaultCgpaSemesters();
    _loadHistory();
  }

  void _initializeDefaultSubjects() {
    _currentSubjects = [
      CourseSubject(
        id: '1',
        name: 'Mobile Application Development',
        creditHours: 4.0,
        grade: 'A',
        gradePoints: 4.0,
      ),
      CourseSubject(
        id: '2',
        name: 'Database Systems',
        creditHours: 4.0,
        grade: 'A-',
        gradePoints: 3.67,
      ),
      CourseSubject(
        id: '3',
        name: 'Software Engineering',
        creditHours: 3.0,
        grade: 'B+',
        gradePoints: 3.33,
      ),
      CourseSubject(
        id: '4',
        name: 'Technical Writing',
        creditHours: 3.0,
        grade: 'A',
        gradePoints: 4.0,
      ),
    ];
  }

  void _initializeDefaultCgpaSemesters() {
    _cgpaSemesters = [
      {'name': 'Semester 1', 'gpaController': TextEditingController(text: '3.65'), 'creditController': TextEditingController(text: '16')},
      {'name': 'Semester 2', 'gpaController': TextEditingController(text: '3.58'), 'creditController': TextEditingController(text: '17')},
      {'name': 'Semester 3', 'gpaController': TextEditingController(text: '3.72'), 'creditController': TextEditingController(text: '18')},
    ];
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final hist = await GpaService.instance.loadSemesterHistory(widget.rollNo);
    if (!mounted) return;
    setState(() {
      _history = hist;
      _isLoading = false;
    });
  }

  Future<void> _saveHistory() async {
    await GpaService.instance.saveSemesterHistory(widget.rollNo, _history);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (var sem in _cgpaSemesters) {
      (sem['gpaController'] as TextEditingController).dispose();
      (sem['creditController'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  double get _currentSemesterGpa {
    return GpaService.instance.calculateSemesterGPA(_currentSubjects);
  }

  double get _currentSemesterCredits {
    double total = 0.0;
    for (var s in _currentSubjects) {
      total += s.creditHours;
    }
    return total;
  }

  double get _cumulativeCgpa {
    return GpaService.instance.calculateCGPA(_history);
  }

  double get _totalEarnedCredits {
    double total = 0.0;
    for (var s in _history) {
      total += s.totalCreditHours;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'GPA & CGPA Calculator',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_rounded, color: Colors.cyanAccent),
            onPressed: _showGradingScaleConfigDialog,
            tooltip: 'Grading Scale Config',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          labelStyle:
              GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Dashboard', icon: Icon(Icons.dashboard_rounded, size: 18)),
            Tab(text: 'Semester GPA', icon: Icon(Icons.calculate_rounded, size: 18)),
            Tab(text: 'CGPA Calculator', icon: Icon(Icons.analytics_rounded, size: 18)),
            Tab(text: 'GPA History', icon: Icon(Icons.history_edu_rounded, size: 18)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildDashboardTab(),
                _buildSemesterGpaTab(),
                _buildCgpaCalculatorTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  // ==========================================
  // TAB 1: DASHBOARD
  // ==========================================
  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 1000,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCuiGpaHeader(),
            const SizedBox(height: 20),

            // Metrics overview
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Cumulative CGPA',
                    _cumulativeCgpa.toStringAsFixed(2),
                    Icons.grade_rounded,
                    Colors.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'Current Semester',
                    _currentSemesterGpa.toStringAsFixed(2),
                    Icons.speed_rounded,
                    AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    'Total Credits',
                    '${_totalEarnedCredits.toInt()} Hrs',
                    Icons.school_rounded,
                    Colors.purpleAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    'Grading System',
                    'COMSATS 4.0',
                    Icons.verified_rounded,
                    const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Shortcuts Grid
            Text(
              'Calculator Tools & Quick Actions',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: Responsive.gridColumns(context, mobile: 2, tablet: 4, desktop: 4),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildQuickActionCard(
                  'Calculate Semester GPA',
                  'Add subjects & grades',
                  Icons.calculate_rounded,
                  AppColors.primary,
                  () => _tabController.animateTo(1),
                ),
                _buildQuickActionCard(
                  'Multi-Semester CGPA',
                  'Combine semester GPAs',
                  Icons.analytics_rounded,
                  Colors.purpleAccent,
                  () => _tabController.animateTo(2),
                ),
                _buildQuickActionCard(
                  'Saved Results',
                  'View previous records',
                  Icons.history_edu_rounded,
                  Colors.amberAccent,
                  () => _tabController.animateTo(3),
                ),
                _buildQuickActionCard(
                  'Grading Scale',
                  'Customize grade points',
                  Icons.tune_rounded,
                  Colors.cyanAccent,
                  _showGradingScaleConfigDialog,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Formula Reference Card
            _buildFormulaReferenceCard(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCuiGpaHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.functions_rounded, size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMSATS Official GPA Engine',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Accurate mathematical calculation for Semester GPA and Cumulative CGPA with custom scale support.',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String val, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Text(
                val,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
      String title, String sub, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 8),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              sub,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaReferenceCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Official Calculation Formulas',
            style: GoogleFonts.poppins(
              color: Colors.amberAccent,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '• Semester GPA = Total Quality Points (Σ Grade Points × Credit Hours) / Total Credit Hours',
            style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            '• CGPA = Total Quality Points of All Semesters / Total Credit Hours of All Semesters',
            style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.8), fontSize: 12),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 2: SEMESTER GPA CALCULATOR
  // ==========================================
  Widget _buildSemesterGpaTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Result Banner
            _buildSemesterGpaResultBanner(),
            const SizedBox(height: 20),

            // Semester Name Field
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _activeSemesterName,
                    onChanged: (v) => _activeSemesterName = v,
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      labelText: 'Semester Name / Tag',
                      labelStyle:
                          GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
                      prefixIcon:
                          const Icon(Icons.bookmark_rounded, color: Colors.white54),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  onPressed: _addNewSubject,
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Add Subject',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // List of Subjects
            Text(
              'Course Subjects (${_currentSubjects.length})',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _currentSubjects.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final subject = _currentSubjects[index];
                return _buildSubjectRowCard(subject, index);
              },
            ),

            const SizedBox(height: 24),

            // Actions Bar (Add Subject, Save to History, Reset)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _resetSemesterSubjects,
                    icon: const Icon(Icons.restart_alt_rounded),
                    label: Text('Reset',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _saveCurrentSemesterToHistory,
                    icon: const Icon(Icons.save_rounded, color: Colors.white),
                    label: Text(
                      'Save to History',
                      style: GoogleFonts.poppins(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSemesterGpaResultBanner() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Calculated Semester GPA',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                _currentSemesterGpa.toStringAsFixed(2),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Total Credits: ${_currentSemesterCredits.toInt()} Hrs',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Scale: $_activeScaleName',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectRowCard(CourseSubject subject, int index) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: subject.name,
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Subject Name (e.g. Data Structures)',
                    hintStyle:
                        GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  onChanged: (v) => subject.name = v,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Colors.redAccent, size: 20),
                onPressed: () {
                  setState(() {
                    _currentSubjects.removeAt(index);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Credit Hours Dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Credits',
                      style: GoogleFonts.poppins(
                          color: Colors.white54, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<double>(
                      value: subject.creditHours,
                      dropdownColor: const Color(0xFF1E293B),
                      style:
                          GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.08),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: [1.0, 2.0, 3.0, 4.0, 5.0, 6.0]
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text('${c.toInt()} Cr'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            subject.creditHours = v;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Grade Dropdown
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Grade',
                      style: GoogleFonts.poppins(
                          color: Colors.white54, fontSize: 11),
                    ),
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      value: _activeGradingScale.containsKey(subject.grade)
                          ? subject.grade
                          : _activeGradingScale.keys.first,
                      dropdownColor: const Color(0xFF1E293B),
                      style:
                          GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.08),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: _activeGradingScale.keys
                          .map((g) => DropdownMenuItem(
                                value: g,
                                child: Text('$g (${_activeGradingScale[g]})'),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            subject.grade = v;
                            subject.gradePoints =
                                _activeGradingScale[v] ?? 0.0;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Quality Points readout
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    Text(
                      'Points',
                      style: GoogleFonts.poppins(
                          color: Colors.white54, fontSize: 10),
                    ),
                    Text(
                      subject.qualityPoints.toStringAsFixed(1),
                      style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _addNewSubject() {
    setState(() {
      _currentSubjects.add(
        CourseSubject(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '',
          creditHours: 3.0,
          grade: 'A',
          gradePoints: _activeGradingScale['A'] ?? 4.0,
        ),
      );
    });
  }

  void _resetSemesterSubjects() {
    setState(() {
      _initializeDefaultSubjects();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Subjects reset to default.')),
    );
  }

  Future<void> _saveCurrentSemesterToHistory() async {
    final sem = SemesterResult.fromSubjects(
      id: 'SEM-${DateTime.now().millisecondsSinceEpoch}',
      semesterName: _activeSemesterName,
      subjects: List.from(_currentSubjects),
    );

    setState(() {
      _history.add(sem);
    });
    await _saveHistory();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "${sem.semesterName}" with GPA ${sem.gpa}!'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  // ==========================================
  // TAB 3: CGPA CALCULATOR
  // ==========================================
  Widget _buildCgpaCalculatorTab() {
    double totalQualityPoints = 0.0;
    double totalCredits = 0.0;

    for (var sem in _cgpaSemesters) {
      final gpa = double.tryParse((sem['gpaController'] as TextEditingController).text) ?? 0.0;
      final credits = double.tryParse((sem['creditController'] as TextEditingController).text) ?? 0.0;
      totalQualityPoints += (gpa * credits);
      totalCredits += credits;
    }

    final double calculatedCgpa =
        totalCredits > 0 ? (totalQualityPoints / totalCredits) : 0.0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Calculated CGPA Display
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF6D28D9)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Overall Calculated CGPA',
                        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        calculatedCgpa.toStringAsFixed(2),
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '${totalCredits.toInt()} Total Credits',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Multi-Semester Results',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _cgpaSemesters.add({
                        'name': 'Semester ${_cgpaSemesters.length + 1}',
                        'gpaController': TextEditingController(text: '3.50'),
                        'creditController': TextEditingController(text: '16'),
                      });
                    });
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded,
                      color: AppColors.primary),
                  label: Text('Add Semester',
                      style: GoogleFonts.poppins(
                          color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _cgpaSemesters.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final sem = _cgpaSemesters[index];
                return _buildCgpaSemesterCard(sem, index);
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCgpaSemesterCard(Map<String, dynamic> sem, int index) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              sem['name'] as String,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: TextField(
              controller: sem['gpaController'] as TextEditingController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'GPA (e.g. 3.50)',
                labelStyle: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: sem['creditController'] as TextEditingController,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                labelText: 'Credit Hours',
                labelStyle: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline_rounded,
                color: Colors.redAccent, size: 20),
            onPressed: () {
              if (_cgpaSemesters.length > 1) {
                setState(() {
                  _cgpaSemesters.removeAt(index);
                });
              }
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 4: GPA HISTORY
  // ==========================================
  Widget _buildHistoryTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Saved Semester History',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_history.isNotEmpty)
                  TextButton.icon(
                    onPressed: () async {
                      setState(() => _history.clear());
                      await _saveHistory();
                    },
                    icon: const Icon(Icons.delete_sweep_rounded,
                        color: Colors.redAccent, size: 18),
                    label: Text(
                      'Clear History',
                      style: GoogleFonts.poppins(
                          color: Colors.redAccent, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (_history.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.history_rounded, size: 56, color: Colors.white38),
                    const SizedBox(height: 12),
                    Text(
                      'No saved semester results found.',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Calculate your GPA on the Semester GPA tab and click "Save to History".',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _history.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _history[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item.semesterName,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'GPA: ${item.gpa.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${item.subjects.length} Subjects • ${item.totalCreditHours.toInt()} Credit Hours • Quality Points: ${item.totalQualityPoints.toStringAsFixed(1)}',
                          style: GoogleFonts.poppins(
                              color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: item.subjects.map((sub) {
                            return Chip(
                              backgroundColor: Colors.white.withValues(alpha: 0.08),
                              side: BorderSide.none,
                              label: Text(
                                '${sub.name.isNotEmpty ? sub.name : "Course"}: ${sub.grade} (${sub.creditHours.toInt()}Cr)',
                                style: GoogleFonts.poppins(
                                    color: Colors.white70, fontSize: 11),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // CONFIGURABLE GRADING SCALE DIALOG
  // ==========================================
  void _showGradingScaleConfigDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.tune_rounded, color: Colors.cyanAccent),
            const SizedBox(width: 10),
            Text(
              'Grading Scale Configuration',
              style: GoogleFonts.poppins(
                  color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Grading Preset:',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 8),
            ListTile(
              title: Text('COMSATS Official (4.0 Scale)',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
              subtitle: Text('A: 4.0, A-: 3.67, B+: 3.33, B: 3.0, C+: 2.33...',
                  style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11)),
              trailing: Radio<String>(
                value: 'COMSATS Official (4.0 Scale)',
                groupValue: _activeScaleName,
                onChanged: (v) {
                  setState(() {
                    _activeScaleName = v!;
                    _activeGradingScale = GpaService.instance.comsatsGradingScale;
                  });
                  Navigator.pop(ctx);
                },
              ),
            ),
            ListTile(
              title: Text('Standard Letter (4.0 Scale)',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13)),
              subtitle: Text('A: 4.0, B+: 3.5, B: 3.0, C+: 2.5, C: 2.0...',
                  style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11)),
              trailing: Radio<String>(
                value: 'Standard Letter (4.0 Scale)',
                groupValue: _activeScaleName,
                onChanged: (v) {
                  setState(() {
                    _activeScaleName = v!;
                    _activeGradingScale =
                        GradingScalePreset.standardFourPoint.scale;
                  });
                  Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
