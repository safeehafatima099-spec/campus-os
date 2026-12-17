import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/issue_model.dart';

class IssueService {
  static final IssueService instance = IssueService._internal();
  IssueService._internal();

  static const String _localPrefsKey = 'cui_issue_reports_cache';

  // Seed data if no issues exist yet
  final List<IssueReport> _defaultSeedIssues = [
    IssueReport(
      id: 'ISS-2025-101',
      title: 'Multimedia Projector Not Working in Room C-14',
      category: 'Classroom Issues',
      description:
          'The projector display turns yellow and cuts out every 5 minutes during lectures.',
      building: 'C Block',
      locationDetails: 'Ground Floor, Room C-14',
      priority: IssuePriority.high,
      status: IssueStatus.inProgress,
      adminResponse:
          'IT technician assigned. Replacement lamp ordered and scheduled for repair.',
      statusHistory: [
        IssueStatusUpdate(
          status: 'Submitted',
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          note: 'Issue submitted by student.',
        ),
        IssueStatusUpdate(
          status: 'Under Review',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          note: 'Verified by C-Block Administrator.',
        ),
        IssueStatusUpdate(
          status: 'In Progress',
          timestamp: DateTime.now().subtract(const Duration(days: 1)),
          note: 'Work order #4029 dispatched to IT Dept.',
        ),
      ],
      studentRollNo: 'FA21-BCS-042',
      studentName: 'Ali Hassan',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      updatedAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    IssueReport(
      id: 'ISS-2025-102',
      title: 'Wi-Fi Disconnections in Central Library',
      category: 'Wi-Fi / Internet Issues',
      description:
          'Campus Wi-Fi drops frequently near study tables on the 1st floor of A-Block library.',
      building: 'A Block',
      locationDetails: 'Central Library, Ground Floor',
      priority: IssuePriority.medium,
      status: IssueStatus.underReview,
      adminResponse: 'Network Operations Center is auditing access points.',
      statusHistory: [
        IssueStatusUpdate(
          status: 'Submitted',
          timestamp: DateTime.now().subtract(const Duration(days: 2)),
          note: 'Issue logged into NOC portal.',
        ),
        IssueStatusUpdate(
          status: 'Under Review',
          timestamp: DateTime.now().subtract(const Duration(hours: 18)),
          note: 'Assigned to NOC Engineer for signal measurement.',
        ),
      ],
      studentRollNo: 'FA21-BCS-042',
      studentName: 'Ali Hassan',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now().subtract(const Duration(hours: 18)),
    ),
    IssueReport(
      id: 'ISS-2025-103',
      title: 'Water Cooler Leakage near Lab 3',
      category: 'Campus Facilities',
      description:
          'Electric water cooler near CS Lab 3 in B-Block has water leakage creating slippery floor.',
      building: 'B Block',
      locationDetails: '1st Floor, Near Computer Lab 3',
      priority: IssuePriority.urgent,
      status: IssueStatus.resolved,
      adminResponse: 'Plumbing repaired and drainage cleared by Estate Office.',
      statusHistory: [
        IssueStatusUpdate(
          status: 'Submitted',
          timestamp: DateTime.now().subtract(const Duration(days: 5)),
          note: 'Complaint registered.',
        ),
        IssueStatusUpdate(
          status: 'In Progress',
          timestamp: DateTime.now().subtract(const Duration(days: 4)),
          note: 'Estate office staff deployed.',
        ),
        IssueStatusUpdate(
          status: 'Resolved',
          timestamp: DateTime.now().subtract(const Duration(days: 3)),
          note: 'Valve replaced. Cleaning verified by supervisor.',
        ),
      ],
      studentRollNo: 'SP22-SE-019',
      studentName: 'Fatima Ahmed',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      updatedAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  Future<List<IssueReport>> getAllIssues() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('issues')
          .orderBy('createdAt', descending: true)
          .get();

      if (snap.docs.isNotEmpty) {
        final list = snap.docs.map((doc) => IssueReport.fromJson(doc.data())).toList();
        await _saveLocalCache(list);
        return list;
      }
    } catch (_) {}

    // Fallback to local storage or seed
    final cached = await _loadLocalCache();
    if (cached.isNotEmpty) return cached;
    await _saveLocalCache(_defaultSeedIssues);
    return _defaultSeedIssues;
  }

  Future<List<IssueReport>> getIssuesForStudent(String rollNo) async {
    final all = await getAllIssues();
    if (rollNo.isEmpty) return all;
    return all
        .where((i) => i.studentRollNo.toUpperCase() == rollNo.toUpperCase())
        .toList();
  }

  Future<IssueReport?> getIssueById(String id) async {
    final all = await getAllIssues();
    try {
      return all.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<bool> submitIssue(IssueReport issue) async {
    try {
      await FirebaseFirestore.instance
          .collection('issues')
          .doc(issue.id)
          .set(issue.toJson());
    } catch (_) {}

    // Save to local cache as well
    final current = await _loadLocalCache();
    current.insert(0, issue);
    await _saveLocalCache(current);
    return true;
  }

  Future<bool> updateIssueStatus({
    required String issueId,
    required IssueStatus newStatus,
    required String adminResponse,
    required String updateNote,
    required String adminName,
  }) async {
    final all = await getAllIssues();
    final index = all.indexWhere((i) => i.id == issueId);
    if (index == -1) return false;

    final existing = all[index];
    final now = DateTime.now();
    final updatedHistory = List<IssueStatusUpdate>.from(existing.statusHistory)
      ..add(
        IssueStatusUpdate(
          status: issueStatusToString(newStatus),
          timestamp: now,
          note: updateNote.isNotEmpty ? updateNote : 'Status changed by $adminName',
          updatedBy: adminName,
        ),
      );

    final updatedIssue = existing.copyWith(
      status: newStatus,
      adminResponse: adminResponse,
      statusHistory: updatedHistory,
      updatedAt: now,
    );

    all[index] = updatedIssue;
    await _saveLocalCache(all);

    try {
      await FirebaseFirestore.instance
          .collection('issues')
          .doc(issueId)
          .update(updatedIssue.toJson());
    } catch (_) {}

    return true;
  }

  String issueStatusToString(IssueStatus s) {
    switch (s) {
      case IssueStatus.pending:
        return 'Submitted';
      case IssueStatus.underReview:
        return 'Under Review';
      case IssueStatus.inProgress:
        return 'In Progress';
      case IssueStatus.resolved:
        return 'Resolved';
    }
  }

  Future<void> _saveLocalCache(List<IssueReport> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(list.map((i) => i.toJson()).toList());
      await prefs.setString(_localPrefsKey, encoded);
    } catch (_) {}
  }

  Future<List<IssueReport>> _loadLocalCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_localPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        return decoded
            .map((item) => IssueReport.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
