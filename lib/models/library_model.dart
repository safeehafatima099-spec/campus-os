import 'package:cloud_firestore/cloud_firestore.dart';

class LibraryBook {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final String publisher;
  final int publicationYear;
  final String shelfLocation;
  final String status; // "Available", "Issued", "Reference Only"
  final int totalCopies;
  final int availableCopies;
  final String description;

  LibraryBook({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.publisher,
    required this.publicationYear,
    required this.shelfLocation,
    required this.status,
    required this.totalCopies,
    required this.availableCopies,
    required this.description,
  });

  bool get isAvailable => status == 'Available' && availableCopies > 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'author': author,
        'isbn': isbn,
        'category': category,
        'publisher': publisher,
        'publicationYear': publicationYear,
        'shelfLocation': shelfLocation,
        'status': status,
        'totalCopies': totalCopies,
        'availableCopies': availableCopies,
        'description': description,
      };

  factory LibraryBook.fromJson(Map<String, dynamic> json) => LibraryBook(
        id: json['id'] ?? '',
        title: json['title'] ?? 'Untitled Book',
        author: json['author'] ?? 'Unknown Author',
        isbn: json['isbn'] ?? 'N/A',
        category: json['category'] ?? 'General',
        publisher: json['publisher'] ?? 'COMSATS Press',
        publicationYear: (json['publicationYear'] as num?)?.toInt() ?? 2023,
        shelfLocation: json['shelfLocation'] ?? 'A Block Ground Floor',
        status: json['status'] ?? 'Available',
        totalCopies: (json['totalCopies'] as num?)?.toInt() ?? 1,
        availableCopies: (json['availableCopies'] as num?)?.toInt() ?? 1,
        description: json['description'] ?? 'No description available.',
      );
}

class IssuedBook {
  final String id;
  final String bookId;
  final String bookTitle;
  final String author;
  final String studentRollNo;
  final String studentName;
  final DateTime issueDate;
  final DateTime dueDate;
  final String returnStatus; // "Issued", "Due Soon", "Overdue", "Returned"
  final double fineAmount;

  IssuedBook({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.author,
    required this.studentRollNo,
    required this.studentName,
    required this.issueDate,
    required this.dueDate,
    required this.returnStatus,
    this.fineAmount = 0.0,
  });

  bool get isOverdue =>
      returnStatus == 'Overdue' ||
      (returnStatus != 'Returned' && DateTime.now().isAfter(dueDate));

  Map<String, dynamic> toJson() => {
        'id': id,
        'bookId': bookId,
        'bookTitle': bookTitle,
        'author': author,
        'studentRollNo': studentRollNo,
        'studentName': studentName,
        'issueDate': issueDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'returnStatus': returnStatus,
        'fineAmount': fineAmount,
      };

  factory IssuedBook.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateVal) {
      if (dateVal is Timestamp) return dateVal.toDate();
      if (dateVal is String) return DateTime.tryParse(dateVal) ?? DateTime.now();
      return DateTime.now();
    }

    return IssuedBook(
      id: json['id'] ?? '',
      bookId: json['bookId'] ?? '',
      bookTitle: json['bookTitle'] ?? 'Issued Book',
      author: json['author'] ?? 'Unknown Author',
      studentRollNo: json['studentRollNo'] ?? '',
      studentName: json['studentName'] ?? 'Student',
      issueDate: parseDate(json['issueDate']),
      dueDate: parseDate(json['dueDate']),
      returnStatus: json['returnStatus'] ?? 'Issued',
      fineAmount: (json['fineAmount'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class LibraryAnnouncement {
  final String id;
  final String title;
  final String content;
  final DateTime date;
  final String categoryTag; // "New Arrival", "Notice", "Timing", "Update"

  LibraryAnnouncement({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.categoryTag,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'date': date.toIso8601String(),
        'categoryTag': categoryTag,
      };

  factory LibraryAnnouncement.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateVal) {
      if (dateVal is Timestamp) return dateVal.toDate();
      if (dateVal is String) return DateTime.tryParse(dateVal) ?? DateTime.now();
      return DateTime.now();
    }

    return LibraryAnnouncement(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      date: parseDate(json['date']),
      categoryTag: json['categoryTag'] ?? 'Notice',
    );
  }
}
