import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure you have google_fonts in pubspec
import '../services/auth_service.dart';
import 'sign_in_screen.dart';

// --- IMPORTS FOR YOUR TOOLS ---
import 'instant_calm_screen.dart';
import 'breathing_exercises_screen.dart';
import 'grounding_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  User? user;

  @override
  void initState() {
    super.initState();
    user = _authService.currentUser;
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD), // Very light clean background
      
      // Floating "SOS" Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const InstantCalmScreen()));
        },
        label: const Text("Instant Calm"),
        icon: const Icon(Icons.bolt),
        backgroundColor: Colors.redAccent.shade200,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. HEADER
              _buildHeader(),
              
              const SizedBox(height: 32),

              // 2. QUOTE OF THE DAY (New)
              _buildQuoteCard(),

              const SizedBox(height: 24),

              // 3. MOOD CHECK-IN (New)
              const Text("Check In", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildMoodCheckInCard(context),

              const SizedBox(height: 24),

              // 4. RECOMMENDED ACTIVITY (New)
              const Text("Recommended for You", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildFeaturedExercise(
                context, 
                title: "Morning Grounding", 
                subtitle: "Start your day with the 5-4-3-2-1 technique.",
                color: Colors.teal,
                icon: Icons.nature_people,
                targetScreen: const GroundingScreen(),
              ),
              const SizedBox(height: 12),
              _buildFeaturedExercise(
                context, 
                title: "Deep Breathing", 
                subtitle: "Take 5 minutes to reset your nervous system.",
                color: Colors.blue,
                icon: Icons.air,
                targetScreen: const BreathingExercisesScreen(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${user?.displayName?.split(' ')[0] ?? 'Friend'} 👋',
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            Text(
              'Let\'s find your balance.',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _signOut,
          child: CircleAvatar(
            radius: 24,
            backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
            backgroundColor: Colors.grey[200],
            child: user?.photoURL == null ? const Icon(Icons.person, color: Colors.grey) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD), // Soft blue
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.format_quote_rounded, color: Colors.blue, size: 40),
          const SizedBox(height: 8),
          Text(
            "Almost everything will work again if you unplug it for a few minutes, including you.",
            style: GoogleFonts.lora(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.blue.shade900,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.bottomRight,
            child: Text(
              "- Anne Lamott",
              style: TextStyle(color: Colors.blue.shade700, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoodCheckInCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to Instant Calm which handles mood logic
        Navigator.push(context, MaterialPageRoute(builder: (_) => const InstantCalmScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.purple.shade400, Colors.deepPurple.shade700],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "How are you feeling?",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Track your mood and get a suggestion.",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedExercise(BuildContext context, {
    required String title, 
    required String subtitle, 
    required Color color, 
    required IconData icon,
    required Widget targetScreen
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => targetScreen));
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}