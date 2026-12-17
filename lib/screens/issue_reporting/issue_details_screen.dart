import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';
import 'issue_tracking_screen.dart';

class IssueDetailsScreen extends StatelessWidget {
  final IssueReport issue;

  const IssueDetailsScreen({super.key, required this.issue});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(issue.status);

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
          'Issue Details (${issue.id})',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.timeline_rounded, color: Colors.cyanAccent),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => IssueTrackingScreen(issue: issue),
                ),
              );
            },
            tooltip: 'Live Tracking',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Status Badge Header
              _buildTopStatusHeader(statusColor),
              const SizedBox(height: 20),

              // Issue Content Card
              _buildContentCard(context),
              const SizedBox(height: 20),

              // Attached Image section if available
              if (issue.imageUrl != null && issue.imageUrl!.isNotEmpty) ...[
                _buildSectionHeader('Attached Photo / Asset'),
                const SizedBox(height: 8),
                _buildImageAttachment(),
                const SizedBox(height: 20),
              ],

              // Admin Response Section
              if (issue.adminResponse != null && issue.adminResponse!.isNotEmpty) ...[
                _buildSectionHeader('Official Admin Response'),
                const SizedBox(height: 8),
                _buildAdminResponseCard(),
                const SizedBox(height: 20),
              ],

              // Track Timeline Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IssueTrackingScreen(issue: issue),
                      ),
                    );
                  },
                  icon: const Icon(Icons.track_changes_rounded,
                      color: Colors.white),
                  label: Text(
                    'View Visual Progress Timeline',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopStatusHeader(Color statusColor) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Status',
                style: GoogleFonts.poppins(color: Colors.white54, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                issue.statusString,
                style: GoogleFonts.poppins(
                  color: statusColor,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Priority: ${issue.priorityString}',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'ID: ${issue.id}',
                  style: GoogleFonts.poppins(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildContentCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            issue.title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          const Divider(color: Colors.white12),
          const SizedBox(height: 14),

          _buildDetailRow('Category', issue.category, Icons.category_rounded),
          _buildDetailRow(
              'Building / Block', issue.building, Icons.apartment_rounded),
          _buildDetailRow('Exact Location', issue.locationDetails,
              Icons.location_on_rounded),
          _buildDetailRow('Submitted By',
              '${issue.studentName} (${issue.studentRollNo})', Icons.person_rounded),
          _buildDetailRow(
              'Submitted Date', _formatDate(issue.createdAt), Icons.calendar_today_rounded),
          _buildDetailRow(
              'Last Updated', _formatDate(issue.updatedAt), Icons.update_rounded),

          const SizedBox(height: 16),
          Text(
            'Description Details:',
            style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              issue.description,
              style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(color: Colors.white54, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildImageAttachment() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: AssetImage(issue.imageUrl!),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildAdminResponseCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.admin_panel_settings_rounded,
              color: Colors.amberAccent, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Campus Admin Desk',
                  style: GoogleFonts.poppins(
                    color: Colors.amberAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  issue.adminResponse!,
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          )
        ],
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
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
