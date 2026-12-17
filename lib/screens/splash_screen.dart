import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {

  // Animation Controllers
  late AnimationController _entranceController;
  late Animation<double> _logoScale;
  late Animation<double> _textScale;
  late Animation<double> _fadeAnimation;

  late AnimationController _loaderFadeController;
  late Animation<double> _loaderOpacity;

  late AnimationController _dotsController;
  late Animation<double> _dot1Animation;
  late Animation<double> _dot2Animation;
  late Animation<double> _dot3Animation;

  @override
  void initState() {
    super.initState();

    // --- 1. Entrance Animation (Fade + Zoom In) ---
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Logo Zoom In
    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    // Text Zoom In
    _textScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    // Fade Animation
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeIn),
    );

    // --- 2. Loader Fade Animation ---
    _loaderFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _loaderOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _loaderFadeController, curve: Curves.easeIn),
    );

    // --- 3. 3 Dots Loader Bounce ---
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _dot1Animation = Tween<double>(begin: 0, end: -15).animate(
      CurvedAnimation(parent: _dotsController, curve: const Interval(0.0, 0.6, curve: Curves.easeInOut)),
    );
    _dot2Animation = Tween<double>(begin: 0, end: -15).animate(
      CurvedAnimation(parent: _dotsController, curve: const Interval(0.2, 0.8, curve: Curves.easeInOut)),
    );
    _dot3Animation = Tween<double>(begin: 0, end: -15).animate(
      CurvedAnimation(parent: _dotsController, curve: const Interval(0.4, 1.0, curve: Curves.easeInOut)),
    );

    // Animation start karein
    _entranceController.forward().then((_) {
      // Animation khatam hone ke baad loader dikhayein
      _loaderFadeController.forward();
    });

    // 3 seconds baad Login Screen par jane ke liye
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _loaderFadeController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Background Image
            Positioned.fill(
              child: Image.asset(
                'assets/campus_building.png',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Logo aur Text (Fade + Zoom In)
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 120.0),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [

                      // Logo Animation
                      ScaleTransition(
                        scale: _logoScale,
                        child: Container(
                          height: 190,
                          width: 190,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.transparent,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/cui_logo.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Text Animation
                      ScaleTransition(
                        scale: _textScale,
                        child: Column(
                          children: [
                            Text(
                              'COMSATS University\nIslamabad',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.2,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Sahiwal Campus',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 3. 3 Dots Loader
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: FadeTransition(
                opacity: _loaderOpacity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildDot(_dot1Animation),
                    const SizedBox(width: 8),
                    _buildDot(_dot2Animation),
                    const SizedBox(width: 8),
                    _buildDot(_dot3Animation),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dots banane ka function
  Widget _buildDot(Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, animation.value),
          child: Container(
            height: 12,
            width: 12,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }
}