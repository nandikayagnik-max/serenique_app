import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../widgets/mood_picker_sheet.dart'; // Reusing your mood picker

class BodyRelaxationScreen extends StatelessWidget {
  const BodyRelaxationScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        title: const Text('Body Relaxation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Release physical tension and connect with your body.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          // 1. Body Mapping
          _buildCard(
            context,
            title: "Body Mapping",
            subtitle: "Identify and release tension spots.",
            icon: Icons.accessibility_rounded,
            color: Colors.blue,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BodyMappingTool())),
          ),

          // 2. Wave Breathing Visual
          _buildCard(
            context,
            title: "Wave Breathing",
            subtitle: "Visual breathing to sync body and mind.",
            icon: Icons.waves,
            color: Colors.teal,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WaveBreathingTool())),
          ),

          // 3. Self-Hug Connection
          _buildCard(
            context,
            title: "Self-Hug Connection",
            subtitle: "A simple gesture to settle your heartbeat.",
            icon: Icons.favorite_rounded,
            color: Colors.pink,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SelfHugTool())),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context,
      {required String title, required String subtitle, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}

// =================================================
// TOOL 1: BODY MAPPING (Interactive)
// =================================================
class BodyMappingTool extends StatefulWidget {
  const BodyMappingTool({super.key});

  @override
  State<BodyMappingTool> createState() => _BodyMappingToolState();
}

class _BodyMappingToolState extends State<BodyMappingTool> {
  // Tracks the state of each body part: 'Neutral', 'Tight', 'Heavy', 'Relaxed'
  final Map<String, String> _bodyParts = {
    'Head': 'Neutral',
    'Shoulders': 'Neutral',
    'Chest': 'Neutral',
    'Stomach': 'Neutral',
    'Arms': 'Neutral',
    'Legs': 'Neutral',
  };

  final FirestoreService _db = FirestoreService();

  Color _getColorForState(String state) {
    switch (state) {
      case 'Tight': return Colors.redAccent;
      case 'Heavy': return Colors.orangeAccent;
      case 'Relaxed': return Colors.greenAccent;
      default: return Colors.blueGrey.withOpacity(0.3);
    }
  }

  void _onPartTapped(String part) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("How does your $part feel?", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              children: ['Tight', 'Heavy', 'Relaxed', 'Neutral'].map((status) {
                return ChoiceChip(
                  label: Text(status),
                  selected: _bodyParts[part] == status,
                  onSelected: (bool selected) {
                    if (selected) {
                      setState(() {
                        _bodyParts[part] = status;
                      });
                      Navigator.pop(ctx);
                    }
                  },
                );
              }).toList(),
            )
          ],
        ),
      ),
    );
  }

  Future<void> _finish() async {
    // 1. Ask for reflection mood
    final mood = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => const MoodPickerSheet(title: "How do you feel after mapping?"),
    );

    if (mood != null && mounted) {
      // 2. Save to Firestore
      await _db.logBodyRelaxation("Body Mapping", _bodyParts, mood);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Body map saved.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Body Mapping"), backgroundColor: Colors.transparent, foregroundColor: Colors.black, elevation: 0),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text("Tap a body part to check in.", style: TextStyle(fontSize: 16, color: Colors.grey)),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                height: 500,
                child: Stack(
                  children: [
                    // Draw the silhouette
                    CustomPaint(size: const Size(300, 500), painter: BodyOutlinePainter()),
                    
                    // Interactive Dots
                    _buildTouchPoint('Head', 150, 40),
                    _buildTouchPoint('Shoulders', 150, 100),
                    _buildTouchPoint('Chest', 150, 150),
                    _buildTouchPoint('Arms', 60, 180), // Left
                    _buildTouchPoint('Arms', 240, 180), // Right
                    _buildTouchPoint('Stomach', 150, 220),
                    _buildTouchPoint('Legs', 110, 350), // Left
                    _buildTouchPoint('Legs', 190, 350), // Right
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: ElevatedButton(
              onPressed: _finish,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(double.infinity, 50)),
              child: const Text("Reflect & Finish"),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTouchPoint(String part, double left, double top) {
    return Positioned(
      left: left - 20, // Center offset
      top: top - 20,
      child: GestureDetector(
        onTap: () => _onPartTapped(part),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _getColorForState(_bodyParts[part]!).withOpacity(0.8),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5)],
          ),
          child: Center(child: _bodyParts[part] != 'Neutral' ? const Icon(Icons.check, size: 16, color: Colors.white) : null),
        ),
      ),
    );
  }
}

// Helper to draw a simple stick figure/silhouette
class BodyOutlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    final path = Path();
    // Head
    canvas.drawCircle(Offset(size.width / 2, 40), 30, paint);
    // Body Line
    path.moveTo(size.width / 2, 70);
    path.lineTo(size.width / 2, 250);
    // Shoulders/Arms
    path.moveTo(size.width / 2, 100);
    path.lineTo(50, 180); // Left arm
    path.moveTo(size.width / 2, 100);
    path.lineTo(250, 180); // Right arm
    // Legs
    path.moveTo(size.width / 2, 250);
    path.lineTo(100, 450); // Left leg
    path.moveTo(size.width / 2, 250);
    path.lineTo(200, 450); // Right leg

    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// =================================================
// TOOL 2: WAVE BREATHING (Animation)
// =================================================
class WaveBreathingTool extends StatefulWidget {
  const WaveBreathingTool({super.key});
  @override
  State<WaveBreathingTool> createState() => _WaveBreathingToolState();
}

class _WaveBreathingToolState extends State<WaveBreathingTool> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final FirestoreService _db = FirestoreService();

  @override
  void initState() {
    super.initState();
    // 4 seconds inhale, 4 seconds exhale = 8 seconds total
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final mood = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      builder: (ctx) => const MoodPickerSheet(title: "How calm do you feel?"),
    );
    if (mood != null && mounted) {
      await _db.logBodyRelaxation("Wave Breathing", {'duration': 'guided'}, mood);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: Colors.black),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              // Use sine wave for height calculation
              // Value goes 0 -> 1. We map 0->0.5 as inhale (up), 0.5->1.0 as exhale (down)
              double t = _controller.value;
              double heightFactor = (math.sin(t * 2 * math.pi - (math.pi / 2)) + 1) / 2;
              
              String text = t < 0.5 ? "Inhale... Rise" : "Exhale... Fall";
              
              return Column(
                children: [
                  const Spacer(),
                  Center(child: Text(text, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w300, color: Colors.teal.shade800))),
                  const Spacer(),
                  Container(
                    height: MediaQuery.of(context).size.height * 0.6 * heightFactor + 100,
                    decoration: BoxDecoration(
                      color: Colors.teal.withOpacity(0.5),
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(400), topRight: Radius.circular(400)),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 30, left: 20, right: 20,
            child: ElevatedButton(
              onPressed: _finish,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.teal, padding: const EdgeInsets.all(16)),
              child: const Text("Finish & Reflect"),
            ),
          )
        ],
      ),
    );
  }
}

// =================================================
// TOOL 3: SELF-HUG (Animation/Guide)
// =================================================
class SelfHugTool extends StatefulWidget {
  const SelfHugTool({super.key});
  @override
  State<SelfHugTool> createState() => _SelfHugToolState();
}

class _SelfHugToolState extends State<SelfHugTool> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final FirestoreService _db = FirestoreService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: Colors.black),
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (ctx, child) => Transform.scale(scale: _scaleAnimation.value, child: child),
              child: const Icon(Icons.favorite, size: 120, color: Colors.pinkAccent),
            ),
            const SizedBox(height: 40),
            const Text("Cross your arms gently.", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              "Breathe slowly. Feel your heartbeat settle. You are safe here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.black54, height: 1.5),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () async {
                final mood = await showModalBottomSheet<String>(
                  context: context, isDismissible: false,
                  builder: (ctx) => const MoodPickerSheet(title: "How do you feel?"),
                );
                if (mood != null && mounted) {
                  await _db.logBodyRelaxation("Self Hug", {}, mood);
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, padding: const EdgeInsets.all(16)),
              child: const Text("I feel settled"),
            )
          ],
        ),
      ),
    );
  }
}