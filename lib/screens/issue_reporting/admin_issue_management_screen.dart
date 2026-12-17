import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../services/issue_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';
import 'issue_details_screen.dart';

class AdminIssueManagementScreen extends StatefulWidget {
  final String adminName;

  const AdminIssueManagementScreen({
    super.key,
    this.adminName = 'Campus Administrator',
  });

  @override
  State<AdminIssueManagementScreen> createState() =>
      _AdminIssueManagementScreenState();
}

class _AdminIssueManagementScreenState
    extends State<AdminIssueManagementScreen> {
  List<IssueReport> _allIssues = [];
  bool _isLoading = true;

  String _searchQuery = '';
  String _statusFilter = 'All';
  String _priorityFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadAllIssues();
  }

  Future<void> _loadAllIssues() async {
    setState(() => _isLoading = true);
    final issues = await IssueService.instance.getAllIssues();
    if (!mounted) return;
    setState(() {
      _allIssues = issues;
      _isLoading = false;
    });
  }

  List<IssueReport> get _filteredIssues {
    return _allIssues.where((issue) {
      final matchesSearch = issue.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          issue.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          issue.studentRollNo.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          issue.building.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == 'All' || issue.statusString == _statusFilter;
      final matchesPriority =
          _priorityFilter == 'All' || issue.priorityString == _priorityFilter;

      return matchesSearch && matchesStatus && matchesPriority;
    }).toList();
  }

  void _showUpdateStatusDialog(IssueReport issue) {
    IssueStatus selectedStatus = issue.status;
    final responseController =
        TextEditingController(text: issue.adminResponse ?? '');
    final noteController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(
              children: [
                const Icon(Icons.admin_panel_settings_rounded,
                    color: Colors.amberAccent),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Manage Ticket (${issue.id})',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    issue.title,
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    'Update Status',
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<IssueStatus>(
                    value: selectedStatus,
                    dropdownColor: const Color(0xFF0F172A),
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: IssueStatus.values
                        .map((s) => DropdownMenuItem(
                              value: s,
                              child: Text(IssueService.instance.issueStatusToString(s)),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedStatus = v);
                    },
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Official Admin Response',
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: responseController,
                    maxLines: 3,
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Enter response visible to student...',
                      hintStyle: GoogleFonts.poppins(
                          color: Colors.white38, fontSize: 12),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Text(
                    'Timeline Update Note',
                    style: GoogleFonts.poppins(
                        color: Colors.white70, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: noteController,
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'e.g. Technician dispatched to C Block...',
                      hintStyle: GoogleFonts.poppins(
                          color: Colors.white38, fontSize: 12),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.08),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text('Cancel',
                    style: GoogleFonts.poppins(color: Colors.white54)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                        setDialogState(() => isSaving = true);
                        await IssueService.instance.updateIssueStatus(
                          issueId: issue.id,
                          newStatus: selectedStatus,
                          adminResponse: responseController.text.trim(),
                          updateNote: noteController.text.trim(),
                          adminName: widget.adminName,
                        );
                        if (!mounted) return;
                        Navigator.pop(ctx);
                        _loadAllIssues();
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text('Save Updates',
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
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
          'Admin Issue Management',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Padding(
              padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
              child: ResponsiveCenter(
                maxWidth: 1000,
                child: Column(
                  children: [
                    // Search & Filters Bar
                    _buildSearchAndFilters(),
                    const SizedBox(height: 16),

                    // Issue Table / List
                    Expanded(
                      child: _filteredIssues.isEmpty
                          ? Center(
                              child: Text(
                                'No matching reported issues.',
                                style: GoogleFonts.poppins(color: Colors.white54),
                              ),
                            )
                          : ListView.separated(
                              itemCount: _filteredIssues.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final issue = _filteredIssues[index];
                                return _buildAdminIssueTile(issue);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Column(
      children: [
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search by Issue ID, Title, Roll No, or Block...',
            hintStyle: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.08),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _statusFilter,
                dropdownColor: const Color(0xFF1E293B),
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Status Filter',
                  labelStyle:
                      GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                items: ['All', 'Submitted', 'Under Review', 'In Progress', 'Resolved']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _statusFilter = v);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String>(
                value: _priorityFilter,
                dropdownColor: const Color(0xFF1E293B),
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  labelText: 'Priority Filter',
                  labelStyle:
                      GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.06),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                items: ['All', 'Low', 'Medium', 'High', 'Urgent']
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _priorityFilter = v);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAdminIssueTile(IssueReport issue) {
    final statusColor = _getStatusColor(issue.status);

    return Card(
      color: Colors.white.withValues(alpha: 0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                issue.id,
                style: GoogleFonts.poppins(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 8),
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
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${issue.studentName} (${issue.studentRollNo}) • ${issue.building} • Priority: ${issue.priorityString}',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                issue.statusString,
                style: GoogleFonts.poppins(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              icon: const Icon(Icons.edit_note_rounded, color: Colors.amberAccent),
              onPressed: () => _showUpdateStatusDialog(issue),
              tooltip: 'Update Status & Response',
            ),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => IssueDetailsScreen(issue: issue)),
          ).then((_) => _loadAllIssues());
        },
      ),
    );
  }

  Color _getStatusColor(IssueStatus s) {
    switch (s) {
      case IssueStatus.pending:
        return Colors.orangeAccent;
      case IssueStatus.underReview:
        return Colors.lightBlueAccent;
      case IssueStatus.inProgress:
        return Colors.amberAccent;
      case IssueStatus.resolved:
        return const Color(0xFF10B981);
    }
  }
}
