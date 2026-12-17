import 'package:cloud_firestore/cloud_firestore.dart';

enum IssueStatus { pending, underReview, inProgress, resolved }

enum IssuePriority { low, medium, high, urgent }

class IssueStatusUpdate {
  final String status;
  final DateTime timestamp;
  final String note;
  final String updatedBy;

  IssueStatusUpdate({
    required this.status,
    required this.timestamp,
    required this.note,
    this.updatedBy = 'System Admin',
  });

  Map<String, dynamic> toJson() => {
        'status': status,
        'timestamp': timestamp.toIso8601String(),
        'note': note,
        'updatedBy': updatedBy,
      };

  factory IssueStatusUpdate.fromJson(Map<String, dynamic> json) =>
      IssueStatusUpdate(
        status: json['status'] ?? 'Submitted',
        timestamp: json['timestamp'] != null
            ? DateTime.tryParse(json['timestamp'].toString()) ?? DateTime.now()
            : DateTime.now(),
        note: json['note'] ?? '',
        updatedBy: json['updatedBy'] ?? 'System Admin',
      );
}

class IssueReport {
  final String id;
  final String title;
  final String category;
  final String description;
  final String building;
  final String locationDetails;
  final IssuePriority priority;
  final String? imageUrl;
  final IssueStatus status;
  final String? adminResponse;
  final List<IssueStatusUpdate> statusHistory;
  final String studentRollNo;
  final String studentName;
  final DateTime createdAt;
  final DateTime updatedAt;

  IssueReport({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.building,
    required this.locationDetails,
    required this.priority,
    this.imageUrl,
    this.status = IssueStatus.pending,
    this.adminResponse,
    required this.statusHistory,
    required this.studentRollNo,
    required this.studentName,
    required this.createdAt,
    required this.updatedAt,
  });

  String get priorityString {
    switch (priority) {
      case IssuePriority.low:
        return 'Low';
      case IssuePriority.medium:
        return 'Medium';
      case IssuePriority.high:
        return 'High';
      case IssuePriority.urgent:
        return 'Urgent';
    }
  }

  String get statusString {
    switch (status) {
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

  static IssuePriority priorityFromString(String priorityStr) {
    switch (priorityStr.toLowerCase()) {
      case 'urgent':
        return IssuePriority.urgent;
      case 'high':
        return IssuePriority.high;
      case 'medium':
        return IssuePriority.medium;
      default:
        return IssuePriority.low;
    }
  }

  static IssueStatus statusFromString(String statusStr) {
    switch (statusStr.toLowerCase()) {
      case 'under review':
      case 'underreview':
        return IssueStatus.underReview;
      case 'in progress':
      case 'inprogress':
        return IssueStatus.inProgress;
      case 'resolved':
        return IssueStatus.resolved;
      default:
        return IssueStatus.pending;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'description': description,
        'building': building,
        'locationDetails': locationDetails,
        'priority': priorityString,
        'imageUrl': imageUrl,
        'status': statusString,
        'adminResponse': adminResponse,
        'statusHistory': statusHistory.map((h) => h.toJson()).toList(),
        'studentRollNo': studentRollNo,
        'studentName': studentName,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory IssueReport.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateVal) {
      if (dateVal is Timestamp) return dateVal.toDate();
      if (dateVal is String) return DateTime.tryParse(dateVal) ?? DateTime.now();
      return DateTime.now();
    }

    final historyList = (json['statusHistory'] as List<dynamic>?)
            ?.map((h) => IssueStatusUpdate.fromJson(Map<String, dynamic>.from(h)))
            .toList() ??
        [];

    return IssueReport(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Untitled Issue',
      category: json['category'] ?? 'Other',
      description: json['description'] ?? '',
      building: json['building'] ?? 'Main Campus',
      locationDetails: json['locationDetails'] ?? '',
      priority: priorityFromString(json['priority'] ?? 'Low'),
      imageUrl: json['imageUrl'],
      status: statusFromString(json['status'] ?? 'Submitted'),
      adminResponse: json['adminResponse'],
      statusHistory: historyList,
      studentRollNo: json['studentRollNo'] ?? '',
      studentName: json['studentName'] ?? 'Anonymous Student',
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
    );
  }

  IssueReport copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? building,
    String? locationDetails,
    IssuePriority? priority,
    String? imageUrl,
    IssueStatus? status,
    String? adminResponse,
    List<IssueStatusUpdate>? statusHistory,
    String? studentRollNo,
    String? studentName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return IssueReport(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      building: building ?? this.building,
      locationDetails: locationDetails ?? this.locationDetails,
      priority: priority ?? this.priority,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      adminResponse: adminResponse ?? this.adminResponse,
      statusHistory: statusHistory ?? this.statusHistory,
      studentRollNo: studentRollNo ?? this.studentRollNo,
      studentName: studentName ?? this.studentName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
