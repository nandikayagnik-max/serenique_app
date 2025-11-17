import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class GroundingScreen extends StatelessWidget {
  const GroundingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use a soft background color for a soothing effect
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Grounding Techniques'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "When you feel overwhelmed, use these tools to bring yourself back to the present moment.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.5),
          ),
          const SizedBox(height: 30),
          
          // Option 1: 5-4-3-2-1 Method
          _buildMenuCard(
            context,
            title: "5-4-3-2-1 Method",
            description: "Engage your 5 senses to anchor yourself.",
            icon: Icons.looks_5,
            color: Colors.teal,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FiveSensesScreen())),
          ),

          // Option 2: Texture Focus
          _buildMenuCard(
            context,
            title: "Texture Focus",
            description: "Describe an object near you in detail.",
            icon: Icons.fingerprint,
            color: Colors.orange,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TextureFocusScreen())),
          ),

          // Option 3: Mental Grounding
          _buildMenuCard(
            context,
            title: "Mental Grounding",
            description: "Simple brain games to distract focus.",
            icon: Icons.psychology,
            color: Colors.purple,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentalGroundingScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context,
      {required String title,
      required String description,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 4),
                  Text(description, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// 1. THE 5-4-3-2-1 METHOD SCREEN
// =======================================================
class FiveSensesScreen extends StatefulWidget {
  const FiveSensesScreen({super.key});

  @override
  State<FiveSensesScreen> createState() => _FiveSensesScreenState();
}

class _FiveSensesScreenState extends State<FiveSensesScreen> {
  final _sightController = TextEditingController();
  final _touchController = TextEditingController();
  final _hearController = TextEditingController();
  final _smellController = TextEditingController();
  final _tasteController = TextEditingController();
  final FirestoreService _db = FirestoreService();
  bool _isSaving = false;

  Future<void> _finishExercise() async {
    setState(() => _isSaving = true);
    
    // Log the data using the new function
    await _db.logGroundingSession('5-4-3-2-1 Method', {
      '5_things_seen': _sightController.text,
      '4_things_felt': _touchController.text,
      '3_things_heard': _hearController.text,
      '2_things_smelled': _smellController.text,
      '1_thing_tasted': _tasteController.text,
    });

    if (mounted) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Session saved! Great job grounding yourself.")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("5-4-3-2-1 Method")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text("List things around you based on the senses below.", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 24),
            _buildInputBox("👀 5 things you see", "Blue chair, sunlight, photo frame...", _sightController),
            _buildInputBox("✋ 4 things you feel", "Fabric of chair, feet on floor...", _touchController),
            _buildInputBox("👂 3 things you hear", "Traffic, fan humming, birds...", _hearController),
            _buildInputBox("👃 2 things you smell", "Coffee, rain, perfume...", _smellController),
            _buildInputBox("👅 1 thing you taste", "Toothpaste, water, mint...", _tasteController),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _finishExercise,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _isSaving 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Finish & Save", style: TextStyle(fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputBox(String label, String hint, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            maxLines: null, // Auto-expand
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

// =======================================================
// 2. TEXTURE FOCUS SCREEN
// =======================================================
class TextureFocusScreen extends StatefulWidget {
  const TextureFocusScreen({super.key});

  @override
  State<TextureFocusScreen> createState() => _TextureFocusScreenState();
}

class _TextureFocusScreenState extends State<TextureFocusScreen> {
  final _controller = TextEditingController();
  final FirestoreService _db = FirestoreService();
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Texture Focus")),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Pick one object near you.",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              "Focus all your attention on it. Describe its texture, weight, temperature, and shape in as much detail as possible.",
              style: TextStyle(fontSize: 16, color: Colors.grey[600], height: 1.5),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _controller,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: "Example: It feels rough like sandpaper, it is cold to the touch, it has a jagged edge...",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : () async {
                  setState(() => _isSaving = true);
                  await _db.logGroundingSession('Texture Focus', {'description': _controller.text});
                  if (mounted) {
                     setState(() => _isSaving = false);
                     Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Complete", style: TextStyle(fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

// =======================================================
// 3. MENTAL GROUNDING SCREEN
// =======================================================
class MentalGroundingScreen extends StatefulWidget {
  const MentalGroundingScreen({super.key});

  @override
  State<MentalGroundingScreen> createState() => _MentalGroundingScreenState();
}

class _MentalGroundingScreenState extends State<MentalGroundingScreen> {
  final List<String> _tasks = [
    "Name 5 objects you see that are blue.",
    "Recite a song lyric you love.",
    "Count backwards from 100 by 7.",
    "Name an animal for every letter of the alphabet (A, B, C...)",
    "Describe your favorite meal in extreme detail.",
    "Name 5 cities you want to visit.",
  ];
  int _currentIndex = 0;
  final FirestoreService _db = FirestoreService();

  void _nextTask() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % _tasks.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mental Grounding")),
      body: Container(
        padding: const EdgeInsets.all(30),
        width: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lightbulb_outline, size: 60, color: Colors.purple),
            ),
            const SizedBox(height: 40),
            const Text("Your Task", style: TextStyle(fontSize: 16, color: Colors.grey, letterSpacing: 1.2)),
            const SizedBox(height: 16),
            Text(
              _tasks[_currentIndex],
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.3),
            ),
            const SizedBox(height: 60),
            OutlinedButton(
              onPressed: _nextTask,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("Give me another task"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                 await _db.logGroundingSession('Mental Grounding', {'last_task_seen': _tasks[_currentIndex]});
                 if(mounted) Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.purple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("I feel grounded now", style: TextStyle(fontSize: 16)),
            )
          ],
        ),
      ),
    );
  }
}