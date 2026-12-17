import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'block_details_screen.dart';
import 'lab_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _searchQuery = '';

  final List<Map<String, dynamic>> _blocks = [
    {
      'name': 'A Block',
      'image': 'assets/a_block.jpg',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor'],
      'isSpecial': false,
    },
    {
      'name': 'B Block',
      'image': 'assets/b_block.jpg',
      'floors': ['Ground Floor'],
      'isSpecial': false,
    },
    {
      'name': 'C Block',
      'image': 'assets/c_block.jpg',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor'],
      'isSpecial': false,
    },
    {
      'name': 'D Block',
      'image': 'assets/d_block.jpg',
      'floors': ['Ground Floor', '1st Floor'],
      'isSpecial': false,
    },
    {
      'name': 'W Block',
      'image': 'assets/w_block.jpg',
      'floors': ['Ground Floor', '1st Floor', '2nd Floor'],
      'isSpecial': false,
    },
    {
      'name': 'Admission Block',
      'image': 'assets/admission_block.jpg',
      'floors': ['Ground Floor'],
      'isSpecial': false,
    },
    {
      'name': 'Mosque',
      'image': 'assets/mosque.jpg',
      'floors': ['Ground Floor'],
      'isSpecial': false,
    },
    {
      'name': 'Cafeteria',
      'image': 'assets/cafeteria.jpg',
      'floors': ['Ground Floor'],
      'isSpecial': false,
    },

    {
      'name': 'Labs',
      'image': 'assets/labs.jpg',
      'isSpecial': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Search filter
    final filteredBlocks = _blocks.where((block) {
      return block['name'].toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      // ==========================================
      // 1. BACKGROUND
      // ==========================================
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset('assets/campus_building.png', fit: BoxFit.cover),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
              child: Container(color: Colors.black.withValues(alpha: 0.4)),
            ),
          ),

          // ==========================================
          // 2. MAIN CONTENT
          // ==========================================
          SafeArea(
            child: CustomScrollView(
              slivers: [
                // HEADER
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Row(
                      children: [
                        const Icon(Icons.grid_view_rounded, color: Colors.blueAccent, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          'CAMPUS HUB',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // SEARCH BAR
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                        style: GoogleFonts.poppins(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search blocks...',
                          hintStyle: GoogleFonts.poppins(color: Colors.white),
                          prefixIcon: const Icon(Icons.search, color: Colors.white),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // TOP BANNER (Discover Comsats)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          Image.asset(
                            'assets/banner.jpg',
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 160,
                                color: Colors.blueGrey,
                                child: const Center(child: Text('Banner Missing', style: TextStyle(color: Colors.white))),
                              );
                            },
                          ),
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 20, left: 20,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('DISCOVER', style: GoogleFonts.poppins(color: Colors.blueAccent, fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold)),
                                Text('COMSATS UNIVERSITY', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 25)),

                // HEADER (University Blocks)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('University Blocks', style: GoogleFonts.poppins(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                            Container(width: 40, height: 3, color: Colors.blueAccent, margin: const EdgeInsets.only(top: 5)),
                          ],
                        ),
                        Text('${filteredBlocks.length} TOTAL', style: GoogleFonts.poppins(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 15)),

                // ==========================================
                // 3. GRID VIEW (Blocks + Labs Card)
                // ==========================================
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverGrid(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      childAspectRatio: 0.8,
                    ),
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final block = filteredBlocks[index];
                        return _buildBlockCard(context, block);
                      },
                      childCount: filteredBlocks.length,
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // CARD BUILDER (Block aur Labs dono ke liye)
  // ==========================================
  Widget _buildBlockCard(BuildContext context, Map<String, dynamic> block) {
    return GestureDetector(
      onTap: () {
        // Check karein ke Labs hai ya normal block
        if (block['isSpecial'] == true && block['name'] == 'Labs') {
          // Labs Card par click karne se Lab Details Screen khule
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LabDetailsScreen(initialLabIndex: 0)),
          );
        } else {
          // Baaki Blocks ke liye BlockDetailsScreen khule
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlockDetailsScreen(
                blockName: block['name'],
                floors: block['floors'],
              ),
            ),
          );
        }
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image
            Image.asset(
              block['image'],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.blueGrey,
                  child: Center(
                    child: Icon(
                      block['isSpecial'] == true ? Icons.computer : Icons.business,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                );
              },
            ),
            // Dark Gradient Overlay
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                    colors: [Colors.black.withValues(alpha: 0.9), Colors.transparent],
                  ),
                ),
              ),
            ),
            // Text
            Positioned(
              bottom: 15, left: 15, right: 15,
              child: Text(
                block['name'],
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}