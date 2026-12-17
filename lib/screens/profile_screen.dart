import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final String rollNo;
  final VoidCallback onBack;

  const ProfileScreen({super.key, required this.rollNo, required this.onBack});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('students')
          .where('rollNo', isEqualTo: widget.rollNo)
          .get();

      if (query.docs.isNotEmpty) {
        setState(() {
          _userData = query.docs.first.data();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // --- LOGOUT FUNCTION ---
  void _logout() async {
    // 1. Firebase se sign out
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    // 2. Wapis Login Screen par bhej dein (Purani saari screens clear karke)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF2563EB)))
          : Column(
        children: [
          // ==========================================
          // 1. TOP BLUE HEADER
          // ==========================================
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(top: 40, bottom: 25, left: 20, right: 20),
            decoration: const BoxDecoration(
              color: Color(0xFF1E3A8A),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Column(
              children: [
                // Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: widget.onBack,
                  ),
                ),

                // Logo
                Container(
                  height: 100, width: 100,
                  child: ClipOval(child: Image.asset('assets/cui_logo.png', fit: BoxFit.cover)),
                ),
                const SizedBox(height: 12),
                Text('COMSATS UNIVERSITY', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.2), textAlign: TextAlign.center),
                Text('ISLAMABAD', style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, letterSpacing: 4), textAlign: TextAlign.center),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Welcome : ', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 16)),
                    Text(
                      _userData?['rollNo'] ?? 'FA24-BCS-001',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ==========================================
          // 2. STUDENT PROFILE DETAILS CARD
          // ==========================================
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A8A),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('STUDENT PROFILE', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12, letterSpacing: 2)),
                        const SizedBox(height: 15),
                        Text('Registration Number:', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                        Text(_userData?['rollNo'] ?? 'N/A', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text('Full Name:', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
                        Text(_userData?['name'] ?? 'N/A', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),

                        // --- LOGOUT BUTTON (Change Password ki jagah) ---
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: _logout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.redAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                            ),
                            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                            label: Text('Logout', style: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ==========================================
                  // 3. BAQI DETAILS
                  // ==========================================
                  _buildInfoCard('FATHER NAME', _userData?['fatherName'] ?? '-'),
                  const SizedBox(height: 10),
                  _buildInfoCard('NATIONALITY', _userData?['nationality'] ?? '-'),
                  const SizedBox(height: 10),
                  _buildInfoCard('DATE OF BIRTH', _userData?['dob'] ?? '-'),
                  const SizedBox(height: 10),
                  _buildInfoCard('CNIC', _userData?['cnic'] ?? '-'),
                  const SizedBox(height: 20),
                  Text('Contact Information', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF64748B))),
                  const SizedBox(height: 10),
                  _buildInfoCard('EMAIL ADDRESS', _userData?['email'] ?? 'N/A'),
                  const SizedBox(height: 10),
                  _buildInfoCard('CONTACT NUMBER', _userData?['phone'] ?? '-'),
                  const SizedBox(height: 10),
                  _buildInfoCard('EMERGENCY CONTACT', _userData?['emergencyContact'] ?? '-'),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8), letterSpacing: 1.0)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: const Color(0xFF0F172A))),
        ],
      ),
    );
  }
}