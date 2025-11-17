import 'package:flutter/material.dart';
import 'dart:async';
import '../services/firestore_service.dart';

// IMPORT YOUR TOOLS
import 'breathing_exercises_screen.dart';
import 'grounding_screen.dart';
import 'mindfulness_screen.dart';
import 'body_relaxation_screen.dart';

class InstantCalmScreen extends StatefulWidget {
  const InstantCalmScreen({Key? key}) : super(key: key);

  @override
  State<InstantCalmScreen> createState() => _InstantCalmScreenState();
}

class _InstantCalmScreenState extends State<InstantCalmScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FirestoreService _db = FirestoreService();
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    // Setup subtle background pulse animation
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  // Logic to route the user based on their selection
  void _handleOption(String reason, Widget targetScreen, String techniqueName) {
    // 1. Log the emergency
    _db.logEmergencyTrigger(reason, techniqueName);
    
    // 2. Navigate to the tool
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => targetScreen),
    );
  }

  // Logic for the "Smart Chatbot" input
  void _analyzeAndRoute() {
    final text = _controller.text.toLowerCase();
    if (text.isEmpty) return;

    String reason = "Custom Input: $text";
    Widget target;
    String name;

    // Simple keyword matching logic
    if (text.contains('anxious') || text.contains('panic') || text.contains('scared')) {
      target = const GroundingScreen();
      name = "Grounding (Auto)";
    } else if (text.contains('focus') || text.contains('distracted') || text.contains('mind')) {
      target = const BreathingExercisesScreen();
      name = "Breathing (Auto)";
    } else if (text.contains('tense') || text.contains('pain') || text.contains('tight')) {
      target = const BodyRelaxationScreen();
      name = "Body Relaxation (Auto)";
    } else {
      // Default fallback
      target = const MindfulnessScreen();
      name = "Mindfulness (Auto)";
    }

    _handleOption(reason, target, name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Dark calming background
      backgroundColor: const Color(0xFF2D3447),
      body: Stack(
        children: [
          // --- 1. Background Pulse Animation ---
          Center(
            child: AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _pulseAnimation.value,
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue.withOpacity(0.1),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.2),
                          blurRadius: 50,
                          spreadRadius: 20,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // --- 2. Content Overlay ---
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Close Button
                  Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70, size: 30),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  const Text(
                    "Instant Calm",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "What are you feeling right now?",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // --- Option Buttons ---
                  _buildOptionButton(
                    "I feel anxious",
                    Icons.waves,
                    Colors.teal,
                    () => _handleOption("Anxiety", const GroundingScreen(), "Grounding"),
                  ),
                  const SizedBox(height: 16),
                  _buildOptionButton(
                    "I can't focus",
                    Icons.center_focus_strong,
                    Colors.blue,
                    () => _handleOption("Lost Focus", const BreathingExercisesScreen(), "Breathing"),
                  ),
                  const SizedBox(height: 16),
                  _buildOptionButton(
                    "I feel tense",
                    Icons.accessibility_new,
                    Colors.orange,
                    () => _handleOption("Physical Tension", const BodyRelaxationScreen(), "Body Relaxation"),
                  ),
                  const SizedBox(height: 16),
                  _buildOptionButton(
                    "I need peace",
                    Icons.self_improvement,
                    Colors.purple,
                    () => _handleOption("Need Peace", const MindfulnessScreen(), "Mindfulness"),
                  ),

                  const Spacer(),

                  // --- Chatbot Input ---
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              hintText: "Or type how you feel...",
                              hintStyle: TextStyle(color: Colors.white38),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _analyzeAndRoute(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.send, color: Colors.blueAccent),
                          onPressed: _analyzeAndRoute,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(String text, IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 20),
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}