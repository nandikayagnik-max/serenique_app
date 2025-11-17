// lib/screens/breathing_exercises_screen.dart

import 'package:flutter/material.dart';
import 'breathing_animation_screen.dart'; // This path is kept
import '../widgets/mood_picker_sheet.dart'; // <-- NEW IMPORT
import 'package:google_fonts/google_fonts.dart';

class BreathingExercisesScreen extends StatelessWidget {
  const BreathingExercisesScreen({Key? key}) : super(key: key);

  // Colors to match Home / Toolkit / Profile
  static const Color _bg = Color(0xFFFDFDFD);
  static const Color _accentBg = Color(0xFFE3F2FD);
  static const Color _accent = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(
          'Breathing Exercises',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: _bg,
        foregroundColor: Colors.black87,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          children: [
            const SizedBox(height: 6),
            _buildExerciseTile(
              context,
              title: 'Diaphragmatic (Belly) Breathing',
              subtitle: 'Lowers stress and reduces blood pressure.',
              icon: Icons.air,
              iconColor: _accent,
              exerciseType: 'diaphragmatic',
            ),
            _buildExerciseTile(
              context,
              title: 'Box Breathing (4-4-4-4)',
              subtitle: 'A simple technique to focus and calm your mind.',
              icon: Icons.crop_square,
              iconColor: _accent,
              exerciseType: 'box_breathing',
            ),
            _buildExerciseTile(
              context,
              title: '4-7-8 Breathing',
              subtitle: 'Helps to reduce anxiety and fall asleep.',
              icon: Icons.nightlight_round,
              iconColor: _accent,
              exerciseType: '4-7-8_breathing',
            ),
            _buildExerciseTile(
              context,
              title: 'Pursed-Lip Breathing',
              subtitle: 'Calms the nervous system and aids relaxation.',
              icon: Icons.self_improvement,
              iconColor: _accent,
              exerciseType: 'pursed_lip',
            ),
            const SizedBox(height: 18),
            // Optional CTA consistent with design: ask for mood first, then navigate
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 6,
                ),
                icon: const Icon(Icons.bolt_rounded),
                label: const Text('Instant Calm'),
                onPressed: () async {
                  // Show mood picker first
                  final moodBefore = await showModalBottomSheet<String>(
                    context: context,
                    backgroundColor: Colors.white,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (ctx) => const MoodPickerSheet(
                      title: 'How are you feeling before?',
                    ),
                  );

                  if (moodBefore != null && context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (c) => BreathingAnimationScreen(
                          exerciseType: 'instant_calm',
                          moodBefore: moodBefore,
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // --- THIS WIDGET IS MODIFIED TO MATCH THEME ---
  Widget _buildExerciseTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required String exerciseType,
  }) {
    return Card(
      color: Colors.white,
      elevation: 3.0,
      margin: const EdgeInsets.only(bottom: 16.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      shadowColor: _accent.withOpacity(0.06),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14.0, horizontal: 16.0),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _accentBg,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: _accent.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: iconColor, size: 26),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            subtitle,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: _accent.withOpacity(0.9),
              height: 1.35,
            ),
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios_rounded, color: _accent, size: 18),
        onTap: () async {
          // 1. Show the mood picker and wait for the result
          final moodBefore = await showModalBottomSheet<String>(
            context: context,
            backgroundColor: Colors.white,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            builder: (ctx) => const MoodPickerSheet(
              title: 'How are you feeling before?',
            ),
          );

          // 2. Only proceed if the user selected a mood (didn't dismiss)
          if (moodBefore != null && context.mounted) {
            // 3. Navigate to the animation screen, passing BOTH values
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BreathingAnimationScreen(
                  exerciseType: exerciseType,
                  moodBefore: moodBefore, // <-- Pass the mood
                ),
              ),
            );
          }
        },
      ),
    );
  }
}