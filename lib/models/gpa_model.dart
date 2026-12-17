class CourseSubject {
  final String id;
  String name;
  double creditHours;
  String grade;
  double gradePoints;

  CourseSubject({
    required this.id,
    required this.name,
    required this.creditHours,
    required this.grade,
    required this.gradePoints,
  });

  double get qualityPoints => creditHours * gradePoints;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'creditHours': creditHours,
        'grade': grade,
        'gradePoints': gradePoints,
      };

  factory CourseSubject.fromJson(Map<String, dynamic> json) => CourseSubject(
        id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: json['name'] ?? '',
        creditHours: (json['creditHours'] as num?)?.toDouble() ?? 3.0,
        grade: json['grade'] ?? 'A',
        gradePoints: (json['gradePoints'] as num?)?.toDouble() ?? 4.0,
      );
}

class SemesterResult {
  final String id;
  String semesterName;
  List<CourseSubject> subjects;
  double totalCreditHours;
  double totalQualityPoints;
  double gpa;

  SemesterResult({
    required this.id,
    required this.semesterName,
    required this.subjects,
    required this.totalCreditHours,
    required this.totalQualityPoints,
    required this.gpa,
  });

  factory SemesterResult.fromSubjects({
    required String id,
    required String semesterName,
    required List<CourseSubject> subjects,
  }) {
    double totalCredits = 0.0;
    double totalPoints = 0.0;
    for (var s in subjects) {
      totalCredits += s.creditHours;
      totalPoints += s.qualityPoints;
    }
    final calcGpa = totalCredits > 0 ? totalPoints / totalCredits : 0.0;

    return SemesterResult(
      id: id,
      semesterName: semesterName,
      subjects: subjects,
      totalCreditHours: totalCredits,
      totalQualityPoints: totalPoints,
      gpa: double.parse(calcGpa.toStringAsFixed(2)),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'semesterName': semesterName,
        'subjects': subjects.map((s) => s.toJson()).toList(),
        'totalCreditHours': totalCreditHours,
        'totalQualityPoints': totalQualityPoints,
        'gpa': gpa,
      };

  factory SemesterResult.fromJson(Map<String, dynamic> json) {
    final rawSubjects = (json['subjects'] as List<dynamic>?)
            ?.map((s) => CourseSubject.fromJson(Map<String, dynamic>.from(s)))
            .toList() ??
        [];
    return SemesterResult(
      id: json['id'] ?? '',
      semesterName: json['semesterName'] ?? 'Semester',
      subjects: rawSubjects,
      totalCreditHours: (json['totalCreditHours'] as num?)?.toDouble() ?? 0.0,
      totalQualityPoints: (json['totalQualityPoints'] as num?)?.toDouble() ?? 0.0,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GradingScalePreset {
  final String name;
  final Map<String, double> scale;

  const GradingScalePreset({
    required this.name,
    required this.scale,
  });

  static const GradingScalePreset comsatsOfficial = GradingScalePreset(
    name: 'COMSATS Official (4.0 Scale)',
    scale: {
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
    },
  );

  static const GradingScalePreset standardFourPoint = GradingScalePreset(
    name: 'Standard Letter (4.0 Scale)',
    scale: {
      'A+': 4.0,
      'A': 4.0,
      'B+': 3.5,
      'B': 3.0,
      'C+': 2.5,
      'C': 2.0,
      'D': 1.0,
      'F': 0.0,
    },
  );
}
