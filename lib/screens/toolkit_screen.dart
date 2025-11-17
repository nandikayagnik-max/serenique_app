import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';

// --- IMPORTS FOR YOUR TOOLS ---
import 'breathing_exercises_screen.dart';
import 'grounding_screen.dart';
import 'mindfulness_screen.dart';
import 'body_relaxation_screen.dart';
import 'instant_calm_screen.dart';

class ToolkitScreen extends StatelessWidget {
  const ToolkitScreen({super.key});

  // Home-like blue accents
  static const Color _bg = Color(0xFFFDFDFD); // same as Home background
  static const Color _accentBg = Color(0xFFE3F2FD); // soft blue card/container
  static const Color _accent = Color(0xFF1565C0); // primary blue (icons/text)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _accentBg,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: _accent.withOpacity(0.12),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.construction_rounded,
                      color: _accent,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Toolkit',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),

            // --- LIST OF TOOLS ---
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                children: [
                  // 0. INSTANT CALM (SOS) — keep red accent
                  _buildToolTile(
                    context,
                    title: 'Instant Calm (SOS)',
                    subtitle: 'Quick relief for overwhelming moments',
                    icon: Icons.bolt_rounded,
                    iconColor: Colors.redAccent,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const InstantCalmScreen(),
                        ),
                      );
                    },
                  ),

                  // 1. Breathing Exercises
                  _buildToolTile(
                    context,
                    title: 'Breathing Exercises',
                    subtitle: 'Techniques to find your calm',
                    icon: Icons.air_rounded,
                    iconColor: _accent,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BreathingExercisesScreen(),
                        ),
                      );
                    },
                  ),

                  // 2. Grounding Techniques
                  _buildToolTile(
                    context,
                    title: 'Grounding Techniques',
                    subtitle: 'Reconnect with the present moment',
                    icon: Icons.nature_people_rounded,
                    iconColor: Colors.teal, // keep a teal variant if desired
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const GroundingScreen(),
                        ),
                      );
                    },
                  ),

                  // 3. Mindfulness Meditation
                  _buildToolTile(
                    context,
                    title: 'Mindfulness Meditation',
                    subtitle: 'Body scan, walking & eating',
                    icon: Icons.self_improvement_rounded,
                    iconColor: Colors.indigo,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MindfulnessScreen(),
                        ),
                      );
                    },
                  ),

                  // 4. Body Relaxation Tools
                  _buildToolTile(
                    context,
                    title: 'Body Relaxation',
                    subtitle: 'Body mapping, wave breathing & self-hug',
                    icon: Icons.spa_rounded,
                    iconColor: Colors.pink.shade400,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const BodyRelaxationScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- HELPER WIDGET ---
  Widget _buildToolTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    // Use the same blue accent for shadows/borders when iconColor is blue-like,
    // otherwise use subtle neutral shadow.
    final Color tileShadow =
        (iconColor == Colors.redAccent) ? Colors.redAccent.withOpacity(0.08) : const Color(0xFF1565C0).withOpacity(0.06);

    return Card(
      elevation: 3,
      shadowColor: tileShadow,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: iconColor, size: 28),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF1565C0).withOpacity(0.9),
          ),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios_rounded,
          color: const Color(0xFF1565C0),
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }
}