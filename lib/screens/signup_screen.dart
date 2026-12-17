import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _agreeTerms = false;
  bool _isLoading = false;

  void _signup() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept Terms & Conditions'), backgroundColor: Colors.redAccent),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Firebase Auth mein account banayein
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Database mein student ki details save karein
      await FirebaseFirestore.instance.collection('students').doc(userCredential.user!.uid).set({
        'name': _nameController.text.trim(),
        'rollNo': _rollNoController.text.trim().toUpperCase(),
        'email': _emailController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account Created Successfully!'), backgroundColor: Colors.green),
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      String errorMsg = 'Signup failed.';
      if (e.code == 'email-already-in-use') errorMsg = 'This email is already registered.';
      if (e.code == 'weak-password') errorMsg = 'Password should be at least 6 characters.';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg), backgroundColor: Colors.redAccent),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: Image.asset('assets/campus_building.png', fit: BoxFit.cover)),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.5)),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 450),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 1.5),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: IconButton(
                                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                              Container(
                                height: 80, width: 80,
                                child: ClipOval(child: Image.asset('assets/cui_logo.png', fit: BoxFit.cover)),
                              ),
                              const SizedBox(height: 16),
                              Text('Create Account', style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                              const SizedBox(height: 24),

                              _buildGlassTextField(hintText: 'Full Name', icon: Icons.person_outline, controller: _nameController),
                              const SizedBox(height: 16),

                              _buildGlassTextField(hintText: 'Roll Number', icon: Icons.badge_outlined, controller: _rollNoController),
                              const SizedBox(height: 16),

                              _buildGlassTextField(hintText: 'Email Address', icon: Icons.email_outlined, controller: _emailController, keyboardType: TextInputType.emailAddress),
                              const SizedBox(height: 16),

                              _buildGlassTextField(
                                hintText: 'Password', icon: Icons.lock_outline, isPassword: true, controller: _passwordController,
                              ),
                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  SizedBox(
                                    height: 24, width: 24,
                                    child: Checkbox(
                                      value: _agreeTerms,
                                      onChanged: (val) => setState(() => _agreeTerms = val!),
                                      activeColor: Colors.white,
                                      checkColor: Colors.blue.shade900,
                                      side: const BorderSide(color: Colors.white, width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        text: 'I agree to the ',
                                        style: GoogleFonts.poppins(fontSize: 13, color: Colors.white),
                                        children: [
                                          TextSpan(text: 'Terms & Conditions', style: GoogleFonts.poppins(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),

                              Container(
                                width: double.infinity, height: 55,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  gradient: const LinearGradient(colors: [Color(0xFF2B65EC), Color(0xFF4A90E2)]),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(16),
                                    onTap: _isLoading ? null : _signup,
                                    child: Center(
                                      child: _isLoading
                                          ? const CircularProgressIndicator(color: Colors.white)
                                          : Text('Sign Up', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: RichText(
                                  text: TextSpan(
                                    text: "Already have an account? ",
                                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.white70),
                                    children: [TextSpan(text: 'Login', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white))],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassTextField({
    required String hintText, required IconData icon, bool isPassword = false, TextEditingController? controller, TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 1),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: isPassword ? !_isPasswordVisible : false,
        style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
          prefixIcon: Padding(padding: const EdgeInsets.only(left: 15, right: 10), child: Icon(icon, color: Colors.white)),
          suffixIcon: isPassword ? IconButton(icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.white), onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible)) : null,
          filled: true, fillColor: Colors.transparent, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 18),
        ),
      ),
    );
  }
}