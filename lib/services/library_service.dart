import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/library_model.dart';

class LibraryService {
  static final LibraryService instance = LibraryService._internal();
  LibraryService._internal();

  static const String _booksCacheKey = 'cui_library_books_cache';
  static const String _issuedCacheKey = 'cui_library_issued_cache';

  final List<LibraryBook> _defaultBooks = [
    LibraryBook(
      id: 'BK-CS-001',
      title: 'Introduction to Algorithms (CLRS)',
      author: 'Thomas H. Cormen, Charles E. Leiserson',
      isbn: '978-0262033848',
      category: 'Computer Science',
      publisher: 'MIT Press',
      publicationYear: 2022,
      shelfLocation: 'CS-A1 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 5,
      availableCopies: 3,
      description:
          'Comprehensive textbook covering algorithms, data structures, graph theory, dynamic programming, and complexity analysis.',
    ),
    LibraryBook(
      id: 'BK-SE-002',
      title: 'Clean Code: Agile Software Craftsmanship',
      author: 'Robert C. Martin',
      isbn: '978-0132350884',
      category: 'Software Engineering',
      publisher: 'Prentice Hall',
      publicationYear: 2021,
      shelfLocation: 'SE-B4 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 4,
      availableCopies: 2,
      description:
          'Handbook of agile software craftsmanship detailing refactoring, unit testing, clean architecture, and code readability.',
    ),
    LibraryBook(
      id: 'BK-CS-003',
      title: 'Operating System Concepts (10th Ed)',
      author: 'Abraham Silberschatz, Peter B. Galvin',
      isbn: '978-1119800361',
      category: 'Computer Science',
      publisher: 'Wiley',
      publicationYear: 2021,
      shelfLocation: 'CS-C2 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 6,
      availableCopies: 4,
      description:
          'Fundamental principles of operating systems, process management, memory paging, file systems, concurrency, and security.',
    ),
    LibraryBook(
      id: 'BK-EE-004',
      title: 'Microelectronic Circuits (8th Ed)',
      author: 'Adel S. Sedra, Kenneth C. Smith',
      isbn: '978-0190853464',
      category: 'Electrical Engineering',
      publisher: 'Oxford University Press',
      publicationYear: 2020,
      shelfLocation: 'EE-D3 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 3,
      availableCopies: 1,
      description:
          'Standard guide for analog and digital electronic circuits, MOSFET amplifiers, and IC design principles.',
    ),
    LibraryBook(
      id: 'BK-ME-005',
      title: 'Shigley’s Mechanical Engineering Design',
      author: 'Richard G. Budynas, Keith J. Nisbett',
      isbn: '978-0073398204',
      category: 'Mechanical Engineering',
      publisher: 'McGraw-Hill Education',
      publicationYear: 2020,
      shelfLocation: 'ME-D1 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 4,
      availableCopies: 2,
      description:
          'Definitive reference on mechanical engineering design, stress analysis, mechanical components, bearings, and gears.',
    ),
    LibraryBook(
      id: 'BK-MTH-006',
      title: 'Linear Algebra and Its Applications',
      author: 'David C. Lay, Steven R. Lay',
      isbn: '978-0134022697',
      category: 'Mathematics',
      publisher: 'Pearson',
      publicationYear: 2021,
      shelfLocation: 'MTH-A3 • A Block Ground Floor',
      status: 'Reference Only',
      totalCopies: 2,
      availableCopies: 2,
      description:
          'In-depth study of vector spaces, matrices, linear transformations, eigenvalues, and computer applications.',
    ),
    LibraryBook(
      id: 'BK-MGT-007',
      title: 'Principles of Marketing & Management',
      author: 'Philip Kotler, Gary Armstrong',
      isbn: '978-0135842829',
      category: 'Management Sciences',
      publisher: 'Pearson',
      publicationYear: 2021,
      shelfLocation: 'MGT-B2 • A Block Ground Floor',
      status: 'Available',
      totalCopies: 5,
      availableCopies: 3,
      description:
          'Essential principles of business administration, strategic marketing, consumer behavior, and brand management.',
    ),
  ];

  final List<LibraryAnnouncement> _defaultAnnouncements = [
    LibraryAnnouncement(
      id: 'ANN-01',
      title: 'Extended Library Hours for Midterm Examinations',
      content:
          'Central Library A-Block Ground Floor will remain open until 06:00 PM starting next Monday for students preparing for midterm exams.',
      date: DateTime.now().subtract(const Duration(days: 1)),
      categoryTag: 'Notice',
    ),
    LibraryAnnouncement(
      id: 'ANN-02',
      title: 'New Books Arrival: Artificial Intelligence & Cloud Computing',
      content:
          'Over 45 new reference books on Generative AI, Machine Learning, Flutter, and Cloud Architecture have been added to the CS & SE sections.',
      date: DateTime.now().subtract(const Duration(days: 3)),
      categoryTag: 'New Arrival',
    ),
    LibraryAnnouncement(
      id: 'ANN-03',
      title: 'Free Access to HEC Digital Library & IEEE Xplore',
      content:
          'All registered CUI Sahiwal students can access IEEE Xplore research papers and ScienceDirect through the campus network and VPN.',
      date: DateTime.now().subtract(const Duration(days: 5)),
      categoryTag: 'Update',
    ),
  ];

  Future<List<LibraryBook>> getBooks() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('library_books').get();
      if (snap.docs.isNotEmpty) {
        final list = snap.docs.map((doc) => LibraryBook.fromJson(doc.data())).toList();
        await _saveBooksCache(list);
        return list;
      }
    } catch (_) {}

    final cached = await _loadBooksCache();
    if (cached.isNotEmpty) return cached;
    await _saveBooksCache(_defaultBooks);
    return _defaultBooks;
  }

  Future<List<IssuedBook>> getIssuedBooks(String rollNo) async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('library_issued')
          .where('studentRollNo', isEqualTo: rollNo.toUpperCase())
          .get();

      if (snap.docs.isNotEmpty) {
        final list = snap.docs.map((doc) => IssuedBook.fromJson(doc.data())).toList();
        await _saveIssuedCache(list);
        return list;
      }
    } catch (_) {}

    final cached = await _loadIssuedCache();
    final studentIssued = cached
        .where((b) => b.studentRollNo.toUpperCase() == rollNo.toUpperCase())
        .toList();

    if (studentIssued.isNotEmpty) return studentIssued;

    // Default mock issued book for user
    final sample = [
      IssuedBook(
        id: 'ISS-BK-901',
        bookId: 'BK-CS-001',
        bookTitle: 'Introduction to Algorithms (CLRS)',
        author: 'Thomas H. Cormen',
        studentRollNo: rollNo.isNotEmpty ? rollNo : 'FA21-BCS-042',
        studentName: 'Student User',
        issueDate: DateTime.now().subtract(const Duration(days: 5)),
        dueDate: DateTime.now().add(const Duration(days: 9)),
        returnStatus: 'Issued',
        fineAmount: 0.0,
      ),
      IssuedBook(
        id: 'ISS-BK-902',
        bookId: 'BK-SE-002',
        bookTitle: 'Clean Code: Agile Software Craftsmanship',
        author: 'Robert C. Martin',
        studentRollNo: rollNo.isNotEmpty ? rollNo : 'FA21-BCS-042',
        studentName: 'Student User',
        issueDate: DateTime.now().subtract(const Duration(days: 18)),
        dueDate: DateTime.now().subtract(const Duration(days: 4)),
        returnStatus: 'Overdue',
        fineAmount: 40.0, // Rs. 10/day for 4 days
      ),
    ];
    await _saveIssuedCache(sample);
    return sample;
  }

  Future<bool> reserveBook({
    required LibraryBook book,
    required String studentRollNo,
    required String studentName,
  }) async {
    final issuedList = await getIssuedBooks(studentRollNo);

    final newIssued = IssuedBook(
      id: 'RES-${DateTime.now().millisecondsSinceEpoch}',
      bookId: book.id,
      bookTitle: book.title,
      author: book.author,
      studentRollNo: studentRollNo,
      studentName: studentName,
      issueDate: DateTime.now(),
      dueDate: DateTime.now().add(const Duration(days: 14)),
      returnStatus: 'Requested',
      fineAmount: 0.0,
    );

    issuedList.insert(0, newIssued);
    await _saveIssuedCache(issuedList);

    try {
      await FirebaseFirestore.instance
          .collection('library_issued')
          .doc(newIssued.id)
          .set(newIssued.toJson());
    } catch (_) {}

    return true;
  }

  Future<List<LibraryAnnouncement>> getAnnouncements() async {
    try {
      final snap = await FirebaseFirestore.instance
          .collection('library_announcements')
          .orderBy('date', descending: true)
          .get();

      if (snap.docs.isNotEmpty) {
        return snap.docs
            .map((doc) => LibraryAnnouncement.fromJson(doc.data()))
            .toList();
      }
    } catch (_) {}
    return _defaultAnnouncements;
  }

  Future<void> _saveBooksCache(List<LibraryBook> books) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_booksCacheKey, jsonEncode(books.map((b) => b.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<LibraryBook>> _loadBooksCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_booksCacheKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        return decoded
            .map((item) => LibraryBook.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _saveIssuedCache(List<IssuedBook> issued) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _issuedCacheKey, jsonEncode(issued.map((b) => b.toJson()).toList()));
    } catch (_) {}
  }

  Future<List<IssuedBook>> _loadIssuedCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_issuedCacheKey);
      if (raw != null && raw.isNotEmpty) {
        final List<dynamic> decoded = jsonDecode(raw);
        return decoded
            .map((item) => IssuedBook.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (_) {}
    return [];
  }
}
