import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/issue_model.dart';
import '../../services/issue_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/responsive.dart';
import 'issue_tracking_screen.dart';

class SubmitIssueScreen extends StatefulWidget {
  final String studentName;
  final String rollNo;

  const SubmitIssueScreen({
    super.key,
    required this.studentName,
    required this.rollNo,
  });

  @override
  State<SubmitIssueScreen> createState() => _SubmitIssueScreenState();
}

class _SubmitIssueScreenState extends State<SubmitIssueScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationDetailsController = TextEditingController();

  String _selectedCategory = 'Classroom Issues';
  String _selectedBuilding = 'C Block';
  IssuePriority _selectedPriority = IssuePriority.medium;
  String? _selectedSampleImage;
  bool _isSubmitting = false;

  final List<String> _categories = [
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

  final List<String> _buildings = [
    'A Block',
    'B Block',
    'C Block',
    'D Block',
    'W Block',
    'Admission Block',
    'Central Library',
    'Cafeteria',
    'Mosque',
    'Transport Area',
    'Other',
  ];

  final List<Map<String, String>> _sampleImages = [
    {'name': 'Projector Problem', 'url': 'assets/c_block.jpg'},
    {'name': 'Lab Computer', 'url': 'assets/labs.jpg'},
    {'name': 'Building Maintenance', 'url': 'assets/a_block.jpg'},
    {'name': 'Cafeteria / Facilities', 'url': 'assets/cafeteria.jpg'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationDetailsController.dispose();
    super.dispose();
  }

  Future<void> _submitIssue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final issueId =
        'ISS-${DateTime.now().year}-${(100 + DateTime.now().millisecond % 900)}';
    final now = DateTime.now();

    final newIssue = IssueReport(
      id: issueId,
      title: _titleController.text.trim(),
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      building: _selectedBuilding,
      locationDetails: _locationDetailsController.text.trim(),
      priority: _selectedPriority,
      imageUrl: _selectedSampleImage,
      status: IssueStatus.pending,
      statusHistory: [
        IssueStatusUpdate(
          status: 'Submitted',
          timestamp: now,
          note: 'Issue successfully registered by ${_getStudentName()}.',
        ),
      ],
      studentRollNo: _getStudentRollNo(),
      studentName: _getStudentName(),
      createdAt: now,
      updatedAt: now,
    );

    final success = await IssueService.instance.submitIssue(newIssue);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Issue submitted successfully! Tracking initiated.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );

      // Navigate straight to tracking screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => IssueTrackingScreen(issue: newIssue),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit issue. Please try again.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _getStudentName() =>
      widget.studentName.isNotEmpty ? widget.studentName : 'Student User';
  String _getStudentRollNo() =>
      widget.rollNo.isNotEmpty ? widget.rollNo : 'FA21-BCS-000';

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
          'Submit New Issue',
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
          maxWidth: 800,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(),
                const SizedBox(height: 24),

                // Issue Title
                _buildSectionTitle('Issue Title *'),
                TextFormField(
                  controller: _titleController,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: _buildInputDecoration(
                    'e.g. Broken AC in Lab 2 / Projector flickering',
                    Icons.title_rounded,
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Please enter issue title' : null,
                ),
                const SizedBox(height: 18),

                // Category & Building Grid
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Category *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            dropdownColor: const Color(0xFF1E293B),
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 13),
                            decoration: _buildInputDecoration(
                                '', Icons.category_rounded),
                            items: _categories
                                .map((c) => DropdownMenuItem(
                                    value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedCategory = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionTitle('Building / Block *'),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedBuilding,
                            dropdownColor: const Color(0xFF1E293B),
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 13),
                            decoration: _buildInputDecoration(
                                '', Icons.apartment_rounded),
                            items: _buildings
                                .map((b) => DropdownMenuItem(
                                    value: b, child: Text(b)))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedBuilding = v);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Specific Location Details
                _buildSectionTitle('Location Details *'),
                TextFormField(
                  controller: _locationDetailsController,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: _buildInputDecoration(
                    'e.g. Ground Floor, Room C-14, Table # 4',
                    Icons.location_on_rounded,
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Please specify exact room or location'
                      : null,
                ),
                const SizedBox(height: 18),

                // Priority Selection
                _buildSectionTitle('Priority Level *'),
                _buildPrioritySelector(),
                const SizedBox(height: 18),

                // Description
                _buildSectionTitle('Issue Description *'),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 4,
                  style: GoogleFonts.poppins(color: Colors.white),
                  decoration: _buildInputDecoration(
                    'Provide detailed information about the issue, equipment involved, frequency, or safety risk...',
                    Icons.description_rounded,
                  ),
                  validator: (v) => v == null || v.trim().length < 10
                      ? 'Please enter a description (at least 10 characters)'
                      : null,
                ),
                const SizedBox(height: 18),

                // Optional Image Attachment
                _buildSectionTitle('Attach Image / Photo (Optional)'),
                _buildImageAttachmentPicker(),
                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submitIssue,
                    child: _isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            'Submit Issue Report',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded, color: Colors.lightBlueAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Submitting as ${_getStudentName()} (${_getStudentRollNo()}). Your ticket will be dispatched to CUI Campus Administration.',
              style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.poppins(color: Colors.white38, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.white54, size: 20),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.08),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: IssuePriority.values.map((priority) {
        final isSelected = _selectedPriority == priority;
        final color = _getPriorityColor(priority);

        String label;
        switch (priority) {
          case IssuePriority.low:
            label = 'Low';
            break;
          case IssuePriority.medium:
            label = 'Medium';
            break;
          case IssuePriority.high:
            label = 'High';
            break;
          case IssuePriority.urgent:
            label = 'Urgent';
            break;
        }

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedPriority = priority),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? color : Colors.white12,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: isSelected ? color : Colors.white70,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildImageAttachmentPicker() {
    return Column(
      children: [
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _sampleImages.length + 1,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Container(
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24, style: BorderStyle.solid),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_a_photo_rounded,
                          color: Colors.white70, size: 24),
                      const SizedBox(height: 4),
                      Text(
                        'Select Asset',
                        style: GoogleFonts.poppins(
                            color: Colors.white60, fontSize: 10),
                      ),
                    ],
                  ),
                );
              }

              final img = _sampleImages[index - 1];
              final isSelected = _selectedSampleImage == img['url'];

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSampleImage = isSelected ? null : img['url'];
                  });
                },
                child: Container(
                  width: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.white12,
                      width: isSelected ? 2 : 1,
                    ),
                    image: DecorationImage(
                      image: AssetImage(img['url']!),
                      fit: BoxFit.cover,
                      colorFilter: isSelected
                          ? null
                          : ColorFilter.mode(
                              Colors.black.withValues(alpha: 0.4), BlendMode.darken),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      color: Colors.black.withValues(alpha: 0.6),
                      child: Text(
                        img['name']!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
}
