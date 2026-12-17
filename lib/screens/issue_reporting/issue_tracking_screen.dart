import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';

class IssueTrackingScreen extends StatelessWidget {
  final IssueReport issue;

  const IssueTrackingScreen({super.key, required this.issue});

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
          'Visual Issue Tracking',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(Responsive.horizontalPadding(context)),
        child: ResponsiveCenter(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              _buildIssueHeaderCard(),
              const SizedBox(height: 24),

              // Visual Stepper Section
              Text(
                'Live Progress Stepper',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              _buildVisualStepper(context),
              const SizedBox(height: 30),

              // Activity Log History Section
              Text(
                'Detailed Status History Log',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              _buildHistoryTimelineList(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIssueHeaderCard() {
    return Container(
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  issue.id,
                  style: GoogleFonts.poppins(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                'Priority: ${issue.priorityString}',
                style: GoogleFonts.poppins(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            issue.title,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${issue.category} • ${issue.building} (${issue.locationDetails})',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualStepper(BuildContext context) {
    final stages = [
      {'title': 'Submitted', 'status': IssueStatus.pending},
      {'title': 'Under Review', 'status': IssueStatus.underReview},
      {'title': 'In Progress', 'status': IssueStatus.inProgress},
      {'title': 'Resolved', 'status': IssueStatus.resolved},
    ];

    int currentStepIndex = _getStepIndex(issue.status);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: List.generate(stages.length, (index) {
              final isPassed = index <= currentStepIndex;
              final isCurrent = index == currentStepIndex;
              const Color emeraldColor = Color(0xFF10B981);
              final Color stepColor = isPassed ? emeraldColor : Colors.white24;

              return Expanded(
                child: Row(
                  children: [
                    // Dot / Icon
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isPassed
                            ? emeraldColor.withValues(alpha: 0.2)
                            : Colors.white.withValues(alpha: 0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent ? emeraldColor : stepColor,
                          width: isCurrent ? 3 : 1.5,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: emeraldColor.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: isPassed
                            ? const Icon(Icons.check_rounded,
                                color: emeraldColor, size: 20)
                            : Text(
                                '${index + 1}',
                                style: GoogleFonts.poppins(
                                  color: Colors.white54,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ),
                    // Line Connector
                    if (index < stages.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          color: index < currentStepIndex
                              ? emeraldColor
                              : Colors.white12,
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: stages.map((s) {
              final String label = s['title'] as String;
              final IssueStatus st = s['status'] as IssueStatus;
              final isPassed = _getStepIndex(st) <= currentStepIndex;
              final isCurrent = st == issue.status;
              const Color emeraldColor = Color(0xFF10B981);

              return Expanded(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: isCurrent
                        ? emeraldColor
                        : (isPassed ? Colors.white : Colors.white38),
                    fontSize: 11,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  int _getStepIndex(IssueStatus status) {
    switch (status) {
      case IssueStatus.pending:
        return 0;
      case IssueStatus.underReview:
        return 1;
      case IssueStatus.inProgress:
        return 2;
      case IssueStatus.resolved:
        return 3;
    }
  }

  Widget _buildHistoryTimelineList() {
    if (issue.statusHistory.isEmpty) {
      return Text(
        'No detailed updates logged yet.',
        style: GoogleFonts.poppins(color: Colors.white54),
      );
    }

    const Color emeraldColor = Color(0xFF10B981);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: issue.statusHistory.length,
      itemBuilder: (context, index) {
        final item = issue.statusHistory[index];
        final isLatest = index == issue.statusHistory.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: isLatest ? emeraldColor : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                if (index < issue.statusHistory.length - 1)
                  Container(
                    width: 2,
                    height: 50,
                    color: Colors.white24,
                  ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item.status,
                          style: GoogleFonts.poppins(
                            color: isLatest ? emeraldColor : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _formatDateTime(item.timestamp),
                          style: GoogleFonts.poppins(
                              color: Colors.white38, fontSize: 11),
                        ),
                      ],
                    ),
                    if (item.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.note,
                        style:
                            GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      'By: ${item.updatedBy}',
                      style: GoogleFonts.poppins(
                          color: AppColors.primary, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
