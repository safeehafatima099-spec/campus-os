import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../services/issue_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';
import 'admin_issue_management_screen.dart';
import 'issue_details_screen.dart';
import 'issue_tracking_screen.dart';
import 'my_issues_screen.dart';
import 'submit_issue_screen.dart';

class IssueReportingDashboardScreen extends StatefulWidget {
  final String studentName;
  final String rollNo;

  const IssueReportingDashboardScreen({
    super.key,
    required this.studentName,
    required this.rollNo,
  });

  @override
  State<IssueReportingDashboardScreen> createState() =>
      _IssueReportingDashboardScreenState();
}

class _IssueReportingDashboardScreenState
    extends State<IssueReportingDashboardScreen> {
  List<IssueReport> _allIssues = [];
  List<IssueReport> _myIssues = [];
  bool _isLoading = true;
  String _selectedCategoryFilter = 'All';

  final List<String> _categories = [
    'All',
    'Classroom Issues',
    'Laboratory Issues',
    'Wi-Fi / Internet Issues',
    'Electricity Issues',
    'Washroom Issues',
    'Library Issues',
    'Faculty / Staff Related Issues',
    'Campus Facilities',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _loadIssues();
  }

  Future<void> _loadIssues() async {
    setState(() => _isLoading = true);
    final issues = await IssueService.instance.getAllIssues();
    final my = await IssueService.instance.getIssuesForStudent(widget.rollNo);
    if (!mounted) return;
    setState(() {
      _allIssues = issues;
      _myIssues = my;
      _isLoading = false;
    });
  }

  int get _totalCount => _allIssues.length;
  int get _pendingCount =>
      _allIssues.where((i) => i.status == IssueStatus.pending).length;
  int get _inProgressCount =>
      _allIssues.where((i) => i.status == IssueStatus.inProgress || i.status == IssueStatus.underReview).length;
  int get _resolvedCount =>
      _allIssues.where((i) => i.status == IssueStatus.resolved).length;

  List<IssueReport> get _filteredIssues {
    if (_selectedCategoryFilter == 'All') return _allIssues;
    return _allIssues
        .where((i) => i.category == _selectedCategoryFilter)
        .toList();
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
          'Issue Reporting System',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white70),
            onPressed: _loadIssues,
            tooltip: 'Refresh Issues',
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_outlined,
                color: Colors.amberAccent),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AdminIssueManagementScreen(
                    adminName: widget.studentName.isNotEmpty
                        ? widget.studentName
                        : 'Admin User',
                  ),
                ),
              );
              _loadIssues();
            },
            tooltip: 'Admin Portal',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadIssues,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: ResponsiveCenter(
                  maxWidth: 1100,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header banner
                      _buildHeaderCard(),
                      const SizedBox(height: 20),

                      // Metrics Row
                      _buildMetricsGrid(),
                      const SizedBox(height: 24),

                      // Action Buttons Bar
                      _buildActionButtons(),
                      const SizedBox(height: 24),

                      // Recent Complaints Section Header & Category Filter
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Campus Issues',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => MyIssuesScreen(
                                    rollNo: widget.rollNo,
                                    studentName: widget.studentName,
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.list_alt_rounded,
                                size: 18, color: AppColors.primary),
                            label: Text(
                              'My Issues (${_myIssues.length})',
                              style: GoogleFonts.poppins(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Horizontal category filters
                      _buildCategoryFilterList(),
                      const SizedBox(height: 16),

                      // Issues List
                      if (_filteredIssues.isEmpty)
                        _buildEmptyState()
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredIssues.length > 10
                              ? 10
                              : _filteredIssues.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final issue = _filteredIssues[index];
                            return _buildIssueTile(issue);
                          },
                        ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        onPressed: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SubmitIssueScreen(
                studentName: widget.studentName,
                rollNo: widget.rollNo,
              ),
            ),
          );
          if (res == true) _loadIssues();
        },
        icon: const Icon(Icons.add_task_rounded, color: Colors.white),
        label: Text(
          'Report Issue',
          style: GoogleFonts.poppins(
              color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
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
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.report_problem_rounded,
                size: 36, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CUI Campus Issue Portal',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Report maintenance, lab, internet, or facilities issues directly to campus administration.',
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsGrid() {
    final cols = Responsive.gridColumns(context, mobile: 2, tablet: 4, desktop: 4);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: cols,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: Responsive.isMobile(context) ? 1.5 : 1.7,
      children: [
        _buildMetricCard('Total Reported', '$_totalCount', Icons.assignment_rounded,
            Colors.blue),
        _buildMetricCard(
            'Pending', '$_pendingCount', Icons.pending_actions_rounded, Colors.orange),
        _buildMetricCard(
            'In Progress', '$_inProgressCount', Icons.run_circle_rounded, Colors.amber),
        _buildMetricCard('Resolved', '$_resolvedCount',
            Icons.check_circle_rounded, const Color(0xFF10B981)),
      ],
    );
  }

  Widget _buildMetricCard(
      String title, String count, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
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
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        return Flex(
          direction: isMobile ? Axis.vertical : Axis.horizontal,
          children: [
            Expanded(
              flex: isMobile ? 0 : 1,
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SubmitIssueScreen(
                          studentName: widget.studentName,
                          rollNo: widget.rollNo,
                        ),
                      ),
                    );
                    if (res == true) _loadIssues();
                  },
                  icon: const Icon(Icons.add_circle_outline_rounded,
                      color: Colors.white),
                  label: Text('Submit New Issue',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            SizedBox(height: isMobile ? 10 : 0, width: isMobile ? 0 : 12),
            Expanded(
              flex: isMobile ? 0 : 1,
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MyIssuesScreen(
                          rollNo: widget.rollNo,
                          studentName: widget.studentName,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes_rounded,
                      color: Colors.cyanAccent),
                  label: Text('My Reported Issues (${_myIssues.length})',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoryFilterList() {
    return SizedBox(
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
            onSelected: (_) => setState(() => _selectedCategoryFilter = cat),
            selectedColor: AppColors.primary,
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            labelStyle: GoogleFonts.poppins(
              color: isSelected ? Colors.white : Colors.white70,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            side: BorderSide(
              color: isSelected ? AppColors.primary : Colors.white24,
            ),
          );
        },
      ),
    );
  }

  Widget _buildIssueTile(IssueReport issue) {
    Color statusColor;
    IconData statusIcon;

    switch (issue.status) {
      case IssueStatus.pending:
        statusColor = Colors.orangeAccent;
        statusIcon = Icons.hourglass_empty_rounded;
        break;
      case IssueStatus.underReview:
        statusColor = Colors.lightBlueAccent;
        statusIcon = Icons.find_in_page_rounded;
        break;
      case IssueStatus.inProgress:
        statusColor = Colors.amberAccent;
        statusIcon = Icons.build_circle_rounded;
        break;
      case IssueStatus.resolved:
        statusColor = const Color(0xFF10B981);
        statusIcon = Icons.check_circle_rounded;
        break;
    }

    return Card(
      color: Colors.white.withValues(alpha: 0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(statusIcon, color: statusColor, size: 24),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                issue.title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getPriorityColor(issue.priority).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                issue.priorityString,
                style: GoogleFonts.poppins(
                  color: _getPriorityColor(issue.priority),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${issue.category} • ${issue.building} (${issue.locationDetails})',
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ID: ${issue.id}',
                    style: GoogleFonts.poppins(color: Colors.white38, fontSize: 11),
                  ),
                  Text(
                    issue.statusString,
                    style: GoogleFonts.poppins(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IssueDetailsScreen(issue: issue),
            ),
          ).then((_) => _loadIssues());
        },
      ),
    );
  }

  Color _getPriorityColor(IssuePriority p) {
    switch (p) {
      case IssuePriority.low:
        return Colors.greenAccent;
      case IssuePriority.medium:
        return Colors.blueAccent;
      case IssuePriority.high:
        return Colors.orangeAccent;
      case IssuePriority.urgent:
        return Colors.redAccent;
    }
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          const Icon(Icons.task_alt_rounded, size: 56, color: Colors.white38),
          const SizedBox(height: 12),
          Text(
            'No issues found in this category.',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Submit New Issue" to report campus maintenance or equipment problems.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
