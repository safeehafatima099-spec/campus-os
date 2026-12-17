import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/library_model.dart';
import '../../services/library_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';

class LibrarySystemScreen extends StatefulWidget {
  final String rollNo;
  final String studentName;

  const LibrarySystemScreen({
    super.key,
    required this.rollNo,
    required this.studentName,
  });

  @override
  State<LibrarySystemScreen> createState() => _LibrarySystemScreenState();
}

class _LibrarySystemScreenState extends State<LibrarySystemScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<LibraryBook> _allBooks = [];
  List<IssuedBook> _myIssuedBooks = [];
  List<LibraryAnnouncement> _announcements = [];
  bool _isLoading = true;

  String _searchQuery = '';
  String _selectedCategoryFilter = 'All';
  String _selectedAvailabilityFilter = 'All';

  final List<String> _categories = [
    'All',
    'Computer Science',
    'Software Engineering',
    'Electrical Engineering',
    'Mechanical Engineering',
    'Management Sciences',
    'Mathematics',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    _loadLibraryData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLibraryData() async {
    setState(() => _isLoading = true);
    final books = await LibraryService.instance.getBooks();
    final issued = await LibraryService.instance.getIssuedBooks(widget.rollNo);
    final anns = await LibraryService.instance.getAnnouncements();

    if (!mounted) return;
    setState(() {
      _allBooks = books;
      _myIssuedBooks = issued;
      _announcements = anns;
      _isLoading = false;
    });
  }

  List<LibraryBook> get _filteredBooks {
    return _allBooks.where((book) {
      final q = _searchQuery.toLowerCase();
      final matchesSearch = book.title.toLowerCase().contains(q) ||
          book.author.toLowerCase().contains(q) ||
          book.isbn.toLowerCase().contains(q) ||
          book.category.toLowerCase().contains(q);

      final matchesCat = _selectedCategoryFilter == 'All' ||
          book.category == _selectedCategoryFilter;

      final matchesAvail = _selectedAvailabilityFilter == 'All' ||
          (_selectedAvailabilityFilter == 'Available' && book.isAvailable) ||
          (_selectedAvailabilityFilter == 'Issued' && book.status == 'Issued') ||
          (_selectedAvailabilityFilter == 'Reference' &&
              book.status == 'Reference Only');

      return matchesSearch && matchesCat && matchesAvail;
    }).toList();
  }

  int get _totalBooksCount => _allBooks.fold(0, (sum, b) => sum + b.totalCopies);
  int get _availableBooksCount =>
      _allBooks.fold(0, (sum, b) => sum + b.availableCopies);
  int get _issuedBooksCount => _myIssuedBooks.length;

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
          'Central Library System',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: _loadLibraryData,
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
            Tab(text: 'Catalogue', icon: Icon(Icons.menu_book_rounded, size: 18)),
            Tab(text: 'Digital Card', icon: Icon(Icons.badge_rounded, size: 18)),
            Tab(text: 'My Issued', icon: Icon(Icons.collections_bookmark_rounded, size: 18)),
            Tab(text: 'Rules', icon: Icon(Icons.gavel_rounded, size: 18)),
            Tab(text: 'Notices', icon: Icon(Icons.campaign_rounded, size: 18)),
            Tab(text: 'Book Details', icon: Icon(Icons.info_outline_rounded, size: 18)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : TabBarView(
              controller: _tabController,
              children: [
                _buildLibraryDashboardTab(),
                _buildBookCatalogueTab(),
                _buildDigitalLibraryCardTab(),
                _buildMyIssuedBooksTab(),
                _buildRulesAndRegulationsTab(),
                _buildAnnouncementsTab(),
                _buildBookDetailsTab(_filteredBooks.isNotEmpty ? _filteredBooks.first : _allBooks.first),
              ],
            ),
    );
  }

  // ==========================================
  // TAB 1: LIBRARY DASHBOARD
  // ==========================================
  Widget _buildLibraryDashboardTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 1050,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLibraryHeaderCard(),
            const SizedBox(height: 20),

            // Stat Metrics Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount:
                  Responsive.gridColumns(context, mobile: 2, tablet: 4, desktop: 4),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              children: [
                _buildStatCard('Total Books', '$_totalBooksCount',
                    Icons.auto_stories_rounded, Colors.blue),
                _buildStatCard('Available Now', '$_availableBooksCount',
                    Icons.check_circle_rounded, const Color(0xFF10B981)),
                _buildStatCard('My Issued Books', '$_issuedBooksCount',
                    Icons.bookmark_added_rounded, Colors.amber),
                _buildStatCard('Location', 'A-Block GF',
                    Icons.location_on_rounded, Colors.purpleAccent),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Service Actions
            Text(
              'Library Services & Quick Navigation',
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
              crossAxisCount:
                  Responsive.gridColumns(context, mobile: 2, tablet: 4, desktop: 4),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildServiceCard('Book Catalogue', 'Search 10,000+ titles',
                    Icons.search_rounded, AppColors.primary, () => _tabController.animateTo(1)),
                _buildServiceCard('Digital Card', 'View student QR pass',
                    Icons.badge_rounded, Colors.purpleAccent, () => _tabController.animateTo(2)),
                _buildServiceCard('My Issued Books', 'Track due dates & fines',
                    Icons.collections_bookmark_rounded, Colors.amberAccent, () => _tabController.animateTo(3)),
                _buildServiceCard('Library Rules', 'Timings & policies',
                    Icons.gavel_rounded, Colors.cyanAccent, () => _tabController.animateTo(4)),
              ],
            ),
            const SizedBox(height: 24),

            // Announcements Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Library Notices',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => _tabController.animateTo(5),
                  child: Text('View All',
                      style: GoogleFonts.poppins(color: AppColors.primary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._announcements.take(2).map((ann) => _buildAnnouncementCard(ann)),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4C1D95), Color(0xFF6D28D9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_library_rounded,
                size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CUI Sahiwal Central Library',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Location: A-Block Ground Floor • Open Mon – Fri: 08:30 AM – 04:30 PM',
                  style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Text(
                count,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceCard(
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
            Icon(icon, color: color, size: 24),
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

  // ==========================================
  // TAB 2: BOOK CATALOGUE
  // ==========================================
  Widget _buildBookCatalogueTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 1050,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar
            TextField(
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by Title, Author, ISBN, or Category...',
                hintStyle:
                    GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Horizontal Category Filters
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategoryFilter == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (_) =>
                        setState(() => _selectedCategoryFilter = cat),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white.withValues(alpha: 0.08),
                    labelStyle: GoogleFonts.poppins(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : Colors.white24,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Book Grid / List
            if (_filteredBooks.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    'No matching books found in catalogue.',
                    style: GoogleFonts.poppins(color: Colors.white54),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _filteredBooks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final book = _filteredBooks[index];
                  return _buildBookCard(book);
                },
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildBookCard(LibraryBook book) {
    Color statusColor;
    if (book.status == 'Available') {
      statusColor = const Color(0xFF10B981);
    } else if (book.status == 'Issued') {
      statusColor = Colors.amberAccent;
    } else {
      statusColor = Colors.purpleAccent;
    }

    return Card(
      color: Colors.white.withValues(alpha: 0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 50,
          height: 65,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.book_rounded, color: AppColors.primary, size: 28),
            ],
          ),
        ),
        title: Text(
          book.title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Author: ${book.author}',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                '${book.category} • Shelf: ${book.shelfLocation}',
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                book.status,
                style: GoogleFonts.poppins(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${book.availableCopies}/${book.totalCopies} Copies',
              style: GoogleFonts.poppins(color: Colors.white38, fontSize: 10),
            ),
          ],
        ),
        onTap: () {
          _showBookDetailsModal(book);
        },
      ),
    );
  }

  // ==========================================
  // TAB 3: DIGITAL LIBRARY CARD
  // ==========================================
  Widget _buildDigitalLibraryCardTab() {
    final String rollNo =
        widget.rollNo.isNotEmpty ? widget.rollNo : 'FA21-BCS-042';
    final String name =
        widget.studentName.isNotEmpty ? widget.studentName : 'Student User';
    final String libraryCardNo = 'CUI-LIB-2025-${(100 + rollNo.hashCode % 899)}';

    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 600,
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Digital Card Box
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF2563EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
                border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Card Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/cui_logo.png',
                            height: 38,
                            errorBuilder: (_, __, ___) => const Icon(
                                Icons.school_rounded,
                                color: Colors.amberAccent,
                                size: 36),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'COMSATS UNIVERSITY',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                'Sahiwal Campus • Central Library',
                                style: GoogleFonts.poppins(
                                  color: Colors.amberAccent,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF10B981)),
                        ),
                        child: Text(
                          'ACTIVE MEMBER',
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF10B981),
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Student Details & QR Code
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'STUDENT NAME',
                              style: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 9),
                            ),
                            Text(
                              name,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),

                            Text(
                              'REGISTRATION / ROLL NO',
                              style: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 9),
                            ),
                            Text(
                              rollNo,
                              style: GoogleFonts.poppins(
                                color: Colors.amberAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 10),

                            Text(
                              'LIBRARY CARD NO',
                              style: GoogleFonts.poppins(
                                  color: Colors.white38, fontSize: 9),
                            ),
                            Text(
                              libraryCardNo,
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Interactive QR Code
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: QrImageView(
                          data: 'CUI-LIB-CARD:$rollNo:$name:$libraryCardNo',
                          version: QrVersions.auto,
                          size: 90.0,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Issued: 01/09/2023',
                        style: GoogleFonts.poppins(
                            color: Colors.white54, fontSize: 11),
                      ),
                      Text(
                        'Valid Thru: 30/08/2026',
                        style: GoogleFonts.poppins(
                            color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Text(
              'Show this digital card at A-Block Central Library counter for book checkout and gate verification.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAB 4: MY ISSUED BOOKS
  // ==========================================
  Widget _buildMyIssuedBooksTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Currently Borrowed & Reserved Books',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (_myIssuedBooks.isEmpty)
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
                    const Icon(Icons.collections_bookmark_outlined,
                        size: 56, color: Colors.white38),
                    const SizedBox(height: 12),
                    Text(
                      'No issued books currently on record.',
                      style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Search books in the catalogue to reserve or borrow items.',
                      style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _myIssuedBooks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = _myIssuedBooks[index];
                  final isOverdue = item.isOverdue;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isOverdue
                          ? Colors.red.withValues(alpha: 0.1)
                          : Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isOverdue
                            ? Colors.redAccent.withValues(alpha: 0.4)
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.bookTitle,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (isOverdue ? Colors.redAccent : Colors.amber)
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.returnStatus,
                                style: GoogleFonts.poppins(
                                  color: isOverdue ? Colors.redAccent : Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Author: ${item.author}',
                          style: GoogleFonts.poppins(
                              color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        const Divider(color: Colors.white12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Issued: ${_formatDate(item.issueDate)}',
                              style: GoogleFonts.poppins(
                                  color: Colors.white54, fontSize: 11),
                            ),
                            Text(
                              'Due: ${_formatDate(item.dueDate)}',
                              style: GoogleFonts.poppins(
                                color: isOverdue
                                    ? Colors.redAccent
                                    : const Color(0xFF10B981),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                        if (isOverdue) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Overdue Fine: Rs. ${item.fineAmount.toInt()} (Rs. 10/day)',
                            style: GoogleFonts.poppins(
                              color: Colors.redAccent,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ]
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
  // TAB 5: RULES & REGULATIONS
  // ==========================================
  Widget _buildRulesAndRegulationsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CUI Central Library Regulations',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            _buildRuleAccordion(
              'Library Timings & Schedule',
              '• Monday to Friday: 08:30 AM – 04:30 PM\n'
                  '• Saturday & Sunday: Closed\n'
                  '• Gazetted Holidays: Closed\n'
                  '• Exam Season Extended Hours: Open until 06:00 PM (As per notification)',
              Icons.schedule_rounded,
            ),
            const SizedBox(height: 10),

            _buildRuleAccordion(
              'Borrowing Policies & Book Quotas',
              '• BS / Undergraduate Students: Maximum 3 books for 14 Days\n'
                  '• MS / MPhil Students: Maximum 5 books for 30 Days\n'
                  '• PhD Scholars: Maximum 7 books for 30 Days\n'
                  '• Faculty Members: Maximum 10 books per semester',
              Icons.book_online_rounded,
            ),
            const SizedBox(height: 10),

            _buildRuleAccordion(
              'Fines & Overdue Return Policy',
              '• Overdue Fine: Rs. 10 per day per book after due date\n'
                  '• Lost / Damaged Book: Full cost replacement + 20% processing fee\n'
                  '• Clearance: Library clearance is mandatory prior to degree completion or semester result release',
              Icons.attach_money_rounded,
            ),
            const SizedBox(height: 10),

            _buildRuleAccordion(
              'Library Code of Conduct',
              '• Silence must be strictly maintained in all reading halls.\n'
                  '• Mobile phones must be kept on silent mode.\n'
                  '• Eating, drinking (except bottled water), and smoking are prohibited.\n'
                  '• Digital ID card must be presented upon request.',
              Icons.security_rounded,
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleAccordion(String title, String content, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: ExpansionTile(
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: Text(
              content,
              style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.8), fontSize: 13, height: 1.6),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 6: ANNOUNCEMENTS
  // ==========================================
  Widget _buildAnnouncementsTab() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Library Updates & Notices',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),

            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _announcements.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return _buildAnnouncementCard(_announcements[index]);
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(LibraryAnnouncement ann) {
    Color tagColor;
    switch (ann.categoryTag) {
      case 'New Arrival':
        tagColor = const Color(0xFF10B981);
        break;
      case 'Notice':
        tagColor = Colors.amberAccent;
        break;
      default:
        tagColor = Colors.lightBlueAccent;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ann.categoryTag,
                  style: GoogleFonts.poppins(
                    color: tagColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                _formatDate(ann.date),
                style: GoogleFonts.poppins(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ann.title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ann.content,
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TAB 7: BOOK DETAILS VIEW
  // ==========================================
  Widget _buildBookDetailsTab(LibraryBook book) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
      child: ResponsiveCenter(
        maxWidth: 800,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 70,
                        height: 95,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary),
                        ),
                        child: const Icon(Icons.book_rounded,
                            size: 40, color: AppColors.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              book.title,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Author: ${book.author}',
                              style: GoogleFonts.poppins(
                                  color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Publisher: ${book.publisher} (${book.publicationYear})',
                              style: GoogleFonts.poppins(
                                  color: Colors.white54, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 12),

                  _buildDetailRow('ISBN', book.isbn, Icons.barcode_reader),
                  _buildDetailRow('Category', book.category, Icons.category_rounded),
                  _buildDetailRow(
                      'Shelf Location', book.shelfLocation, Icons.place_rounded),
                  _buildDetailRow('Total Copies', '${book.totalCopies}', Icons.numbers_rounded),
                  _buildDetailRow(
                      'Available Copies', '${book.availableCopies}', Icons.check_circle_outline_rounded),
                  _buildDetailRow('Borrowing Status', book.status, Icons.info_rounded),

                  const SizedBox(height: 16),
                  Text(
                    'Abstract / Description:',
                    style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    book.description,
                    style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.8), fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            book.isAvailable ? AppColors.primary : Colors.grey,
                      ),
                      onPressed: book.isAvailable
                          ? () async {
                              final res = await LibraryService.instance.reserveBook(
                                book: book,
                                studentRollNo: widget.rollNo.isNotEmpty
                                    ? widget.rollNo
                                    : 'FA21-BCS-042',
                                studentName: widget.studentName.isNotEmpty
                                    ? widget.studentName
                                    : 'Student User',
                              );
                              if (res) {
                                _loadLibraryData();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        'Book "${book.title}" reserved successfully! Added to My Issued Books.'),
                                    backgroundColor: const Color(0xFF10B981),
                                  ),
                                );
                                _tabController.animateTo(3);
                              }
                            }
                          : null,
                      icon: const Icon(Icons.bookmark_add_rounded, color: Colors.white),
                      label: Text(
                        book.isAvailable
                            ? 'Reserve / Request Book'
                            : 'Currently Unavailable for Checkout',
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showBookDetailsModal(LibraryBook book) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E293B),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              book.title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Author: ${book.author} • ${book.category}',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 14),
            Text(
              'Shelf Location: ${book.shelfLocation}',
              style: GoogleFonts.poppins(color: Colors.amberAccent, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              book.description,
              style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: book.isAvailable
                    ? () async {
                        Navigator.pop(ctx);
                        await LibraryService.instance.reserveBook(
                          book: book,
                          studentRollNo: widget.rollNo.isNotEmpty
                              ? widget.rollNo
                              : 'FA21-BCS-042',
                          studentName: widget.studentName.isNotEmpty
                              ? widget.studentName
                              : 'Student User',
                        );
                        _loadLibraryData();
                        _tabController.animateTo(3);
                      }
                    : null,
                child: Text(
                  book.isAvailable ? 'Reserve Book Now' : 'Not Available',
                  style: GoogleFonts.poppins(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
