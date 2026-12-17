import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gpa_model.dart';

class GpaService {
  static final GpaService instance = GpaService._internal();
  GpaService._internal();

  static const String _gpaHistoryKeyPrefix = 'cui_gpa_history_';

  // COMSATS Official Grading System Map
  final Map<String, double> comsatsGradingScale = {
    'A': 4.0,
    'A-': 3.67,
    'B+': 3.33,
    'B': 3.0,
    'B-': 2.67,
    'C+': 2.33,
    'C': 2.0,
    'C-': 1.67,
    'D+': 1.33,
    'D': 1.0,
    'F': 0.0,
  };

  double getGradePoints(String grade, {Map<String, double>? customScale}) {
    final scale = customScale ?? comsatsGradingScale;
    return scale[grade.toUpperCase().trim()] ?? 0.0;
  }

  double calculateSemesterGPA(List<CourseSubject> subjects) {
    if (subjects.isEmpty) return 0.0;
    double totalQualityPoints = 0.0;
    double totalCredits = 0.0;

    for (var sub in subjects) {
      if (sub.creditHours > 0) {
        totalQualityPoints += (sub.creditHours * sub.gradePoints);
        totalCredits += sub.creditHours;
      }
    }

    if (totalCredits == 0) return 0.0;
    final gpa = totalQualityPoints / totalCredits;
    return double.parse(gpa.toStringAsFixed(2));
  }

  double calculateCGPA(List<SemesterResult> semesters) {
    if (semesters.isEmpty) return 0.0;
    double totalQualityPoints = 0.0;
    double totalCredits = 0.0;

    for (var sem in semesters) {
      totalQualityPoints += sem.totalQualityPoints;
      totalCredits += sem.totalCreditHours;
    }

    if (totalCredits == 0) return 0.0;
    final cgpa = totalQualityPoints / totalCredits;
    return double.parse(cgpa.toStringAsFixed(2));
  }

  Future<List<SemesterResult>> loadSemesterHistory(String rollNo) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_gpaHistoryKeyPrefix${rollNo.trim().toUpperCase()}';
      final raw = prefs.getString(key);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> jsonList = jsonDecode(raw);
        return jsonList
            .map((item) => SemesterResult.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return _getDefaultSampleHistory();
  }

  Future<bool> saveSemesterHistory(String rollNo, List<SemesterResult> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '$_gpaHistoryKeyPrefix${rollNo.trim().toUpperCase()}';
      final encoded = jsonEncode(history.map((s) => s.toJson()).toList());
      return await prefs.setString(key, encoded);
    } catch (_) {
      return false;
    }
  }

  List<SemesterResult> _getDefaultSampleHistory() {
    return [
      SemesterResult.fromSubjects(
        id: 'SEM-1',
        semesterName: 'Semester 1 (Fall 2023)',
        subjects: [
          CourseSubject(
            id: '101',
            name: 'Programming Fundamentals',
            creditHours: 4,
            grade: 'A',
            gradePoints: 4.0,
          ),
          CourseSubject(
            id: '102',
            name: 'Calculus & Analytical Geometry',
            creditHours: 3,
            grade: 'A-',
            gradePoints: 3.67,
          ),
          CourseSubject(
            id: '103',
            name: 'English Composition',
            creditHours: 3,
            grade: 'B+',
            gradePoints: 3.33,
          ),
          CourseSubject(
            id: '104',
            name: 'Applied Physics',
            creditHours: 3,
            grade: 'A',
            gradePoints: 4.0,
          ),
        ],
      ),
      SemesterResult.fromSubjects(
        id: 'SEM-2',
        semesterName: 'Semester 2 (Spring 2024)',
        subjects: [
          CourseSubject(
            id: '201',
            name: 'Object Oriented Programming',
            creditHours: 4,
            grade: 'A',
            gradePoints: 4.0,
          ),
          CourseSubject(
            id: '202',
            name: 'Discrete Structures',
            creditHours: 3,
            grade: 'B+',
            gradePoints: 3.33,
          ),
          CourseSubject(
            id: '203',
            name: 'Digital Logic Design',
            creditHours: 4,
            grade: 'A-',
            gradePoints: 3.67,
          ),
          CourseSubject(
            id: '204',
            name: 'Communication Skills',
            creditHours: 3,
            grade: 'A',
            gradePoints: 4.0,
          ),
        ],
      ),
    ];
  }
}
