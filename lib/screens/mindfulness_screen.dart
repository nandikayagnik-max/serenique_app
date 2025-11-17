import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/firestore_service.dart';

class MindfulnessScreen extends StatelessWidget {
  const MindfulnessScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Mindfulness Meditation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "Find your center with these guided practices.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),

          _buildMeditationCard(
            context,
            title: "Body Scan Meditation",
            description: "Release tension by scanning your body.",
            icon: Icons.accessibility_new_rounded,
            color: Colors.indigo,
            audioFile: "body_scan.mp3",
          ),

          _buildMeditationCard(
            context,
            title: "Mindful Walking",
            description: "Bring awareness to movement and nature.",
            icon: Icons.directions_walk_rounded,
            color: Colors.green,
            audioFile: "mindful_walking.mp3",
          ),

          _buildMeditationCard(
            context,
            title: "Mindful Eating",
            description: "Savor every bite and reconnect with food.",
            icon: Icons.restaurant_rounded,
            color: Colors.orange,
            audioFile: "mindful_eating.mp3",
          ),
        ],
      ),
    );
  }

  Widget _buildMeditationCard(BuildContext context,
      {required String title,
      required String description,
      required IconData icon,
      required Color color,
      required String audioFile}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MeditationPlayerScreen(
                title: title,
                description: description,
                audioFile: audioFile,
                color: color,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text(description,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_outline, size: 32, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class MeditationPlayerScreen extends StatefulWidget {
  final String title;
  final String description;
  final String audioFile;
  final Color color;

  const MeditationPlayerScreen({
    Key? key,
    required this.title,
    required this.description,
    required this.audioFile,
    required this.color,
  }) : super(key: key);

  @override
  State<MeditationPlayerScreen> createState() => _MeditationPlayerScreenState();
}

class _MeditationPlayerScreenState extends State<MeditationPlayerScreen> {
  final FirestoreService _db = FirestoreService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  int _selectedDurationMinutes = 5;
  int _remainingSeconds = 5 * 60;
  Timer? _timer;
  bool _isPlaying = false;

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _setDuration(int minutes) {
    if (_isPlaying) return;
    setState(() {
      _selectedDurationMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _togglePlay() async {
    if (_isPlaying) {
      _timer?.cancel();
      await _audioPlayer.pause();
      setState(() => _isPlaying = false);
    } else {
      try {
         await _audioPlayer.play(AssetSource('sounds/${widget.audioFile}'));
      } catch(e) {
        print("Audio file missing, playing timer only.");
      }
      setState(() => _isPlaying = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _finishSession();
          }
        });
      });
    }
  }

  Future<void> _finishSession() async {
    _timer?.cancel();
    _audioPlayer.stop();
    setState(() => _isPlaying = false);
    await _db.logMeditationSession(widget.title, _selectedDurationMinutes);
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text("Namaste 🙏"),
          content: Text("Completed $_selectedDurationMinutes mins of ${widget.title}."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                Navigator.of(context).pop();
              },
              child: const Text("Done"),
            )
          ],
        ),
      );
    }
  }

  String _formatTime(int totalSeconds) {
    int min = totalSeconds ~/ 60;
    int sec = totalSeconds % 60;
    return "${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.self_improvement, size: 80, color: widget.color),
            const SizedBox(height: 24),
            Text(widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(widget.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey[600])),
            const SizedBox(height: 40),
            Text(_formatTime(_remainingSeconds),
                style: TextStyle(fontSize: 60, fontWeight: FontWeight.w300, color: widget.color)),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [3, 5, 10, 20].map((min) {
                bool isSelected = _selectedDurationMinutes == min;
                return GestureDetector(
                  onTap: () => _setDuration(min),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSelected ? widget.color : Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Text("$min",
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        )),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            const Text("Minutes", style: TextStyle(color: Colors.grey)),
            const Spacer(),
            GestureDetector(
              onTap: _togglePlay,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: widget.color.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 5))
                  ],
                ),
                child: Icon(_isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}