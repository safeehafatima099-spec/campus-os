import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../services/issue_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';
import 'issue_details_screen.dart';

class MyIssuesScreen extends StatefulWidget {
  final String rollNo;
  final String studentName;

  const MyIssuesScreen({
    super.key,
    required this.rollNo,
    required this.studentName,
  });

  @override
  State<MyIssuesScreen> createState() => _MyIssuesScreenState();
}

class _MyIssuesScreenState extends State<MyIssuesScreen> {
  List<IssueReport> _myIssues = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyIssues();
  }

  Future<void> _loadMyIssues() async {
    setState(() => _isLoading = true);
    final issues = await IssueService.instance.getIssuesForStudent(widget.rollNo);
    if (!mounted) return;
    setState(() {
      _myIssues = issues;
      _isLoading = false;
    });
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
          'My Reported Issues',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _loadMyIssues,
              child: Padding(
                padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
                child: ResponsiveCenter(
                  maxWidth: 900,
                  child: _myIssues.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          itemCount: _myIssues.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final issue = _myIssues[index];
                            return _buildIssueCard(issue);
                          },
                        ),
                ),
              ),
            ),
    );
  }

  Widget _buildIssueCard(IssueReport issue) {
    final statusColor = _getStatusColor(issue.status);

    return Card(
      color: Colors.white.withValues(alpha: 0.06),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IssueDetailsScreen(issue: issue),
            ),
          ).then((_) => _loadMyIssues());
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      issue.id,
                      style: GoogleFonts.poppins(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(radius: 4, backgroundColor: statusColor),
                        const SizedBox(width: 6),
                        Text(
                          issue.statusString,
                          style: GoogleFonts.poppins(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                issue.title,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                issue.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 12),
              const Divider(color: Colors.white12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.category_outlined,
                          size: 14, color: Colors.white54),
                      const SizedBox(width: 4),
                      Text(
                        issue.category,
                        style:
                            GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                  Text(
                    'Submitted: ${_formatDate(issue.createdAt)}',
                    style: GoogleFonts.poppins(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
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

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.assignment_turned_in_outlined,
              size: 64, color: Colors.white38),
          const SizedBox(height: 16),
          Text(
            'No reported issues found for ${widget.rollNo}',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Any issues you submit will appear here with live tracking status.',
            style: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
