// lib/screens/breathing_animation_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/firestore_service.dart'; // Your Firestore service
import '../widgets/mood_picker_sheet.dart'; // <-- NEW IMPORT

// --- Configuration (No changes here) ---
const Map<String, List<Map<String, dynamic>>> exerciseData = {
  'box_breathing': [
    {'label': 'Inhale', 'duration': 4},
    {'label': 'Hold', 'duration': 4},
    {'label': 'Exhale', 'duration': 4},
    {'label': 'Hold', 'duration': 4},
  ],
  // ... (other exercise data)
  'diaphragmatic': [
    {'label': 'Inhale Deeply', 'duration': 5},
    {'label': 'Exhale Slowly', 'duration': 5},
  ],
  'pursed_lip': [
    {'label': 'Inhale (Nose)', 'duration': 2},
    {'label': 'Exhale (Lips)', 'duration': 4},
  ],
};

class BreathingAnimationScreen extends StatefulWidget {
  final String exerciseType;
  final String moodBefore; // <-- NEW: Accept moodBefore

  const BreathingAnimationScreen({
    Key? key,
    required this.exerciseType,
    required this.moodBefore, // <-- NEW
  }) : super(key: key);

  @override
  _BreathingAnimationScreenState createState() =>
      _BreathingAnimationScreenState();
}

class _BreathingAnimationScreenState extends State<BreathingAnimationScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Map<String, dynamic>> _steps;
  int _currentStepIndex = 0;
  bool _isPaused = false;

  // --- Timers & State ---
  Timer? _stepTimer;
  final Stopwatch _stepStopwatch = Stopwatch();
  late Animation<double> _sizeAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int _countdownSeconds = 0;
  Timer? _countdownTimer;
  final Stopwatch _sessionStopwatch = Stopwatch();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _steps = exerciseData[widget.exerciseType] ?? exerciseData['diaphragmatic']!;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _sizeAnimation = Tween<double>(begin: 150.0, end: 300.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
    _startStep();
    _sessionStopwatch.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    _stepTimer?.cancel();
    _countdownTimer?.cancel();
    _stepStopwatch.stop();
    _audioPlayer.dispose();
    _sessionStopwatch.stop();
    super.dispose();
  }

  // --- All helper functions (_playSound, _startStep, _nextStep, _togglePause) ---
  // --- are unchanged and correct from your last version ---
  
  Future<void> _playSound(String label) async {
    String soundFile = '';
    String labelLower = label.toLowerCase();
    if (labelLower.contains('inhale')) {
      soundFile = 'inhale.mp3';
    } else if (labelLower.contains('exhale')) {
      soundFile = 'exhale.mp3';
    } else if (labelLower.contains('hold')) {
      soundFile = 'hold.mp3';
    }
    if (soundFile.isNotEmpty) {
      await _audioPlayer.play(AssetSource('sounds/$soundFile'));
    }
  }

  void _startStep() {
    if (_isPaused) return;
    final step = _steps[_currentStepIndex];
    final label = step['label'] as String;
    final duration = step['duration'] as int;

    setState(() {
      _countdownSeconds = duration;
    });
    _playSound(label);

    _controller.duration = Duration(seconds: duration);
    if (label.toLowerCase().contains('inhale')) {
      _controller.forward(from: 0.0);
    } else if (label.toLowerCase().contains('exhale')) {
      _controller.reverse(from: 1.0);
    } else {
      final prevStepIndex =
          (_currentStepIndex - 1 + _steps.length) % _steps.length;
      final prevLabel = _steps[prevStepIndex]['label'] as String;
      if (prevLabel.toLowerCase().contains('inhale')) {
        _controller.value = 1.0;
      } else {
        _controller.value = 0.0;
      }
    }

    _stepTimer?.cancel();
    _stepTimer = Timer(Duration(seconds: duration), _nextStep);
    _stepStopwatch.reset();
    _stepStopwatch.start();

    _countdownTimer?.cancel();
    _countdownTimer =
        Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdownSeconds > 1) {
        setState(() {
          _countdownSeconds--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _nextStep() {
    _stepStopwatch.stop();
    _countdownTimer?.cancel();
    _currentStepIndex = (_currentStepIndex + 1) % _steps.length;
    _startStep();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;

      if (_isPaused) {
        _controller.stop();
        _stepTimer?.cancel();
        _countdownTimer?.cancel();
        _stepStopwatch.stop();
        _audioPlayer.pause();
        _sessionStopwatch.stop();
      } else {
        _sessionStopwatch.start();
        final step = _steps[_currentStepIndex];
        final label = step['label'] as String;
        final duration = step['duration'] as int;

        if (label.toLowerCase().contains('inhale')) {
          _controller.forward();
        } else if (label.toLowerCase().contains('exhale')) {
          _controller.reverse();
        }

        final totalDurationMs = duration * 1000;
        final elapsedMs = _stepStopwatch.elapsedMilliseconds;
        final remainingMs = totalDurationMs - elapsedMs;

        if (remainingMs > 0) {
          _stepTimer = Timer(Duration(milliseconds: remainingMs), _nextStep);
          _stepStopwatch.start();
          _audioPlayer.resume();
        } else {
          _nextStep();
          return;
        }

        final remainingSeconds = (remainingMs / 1000).ceil();
        final firstTickMs = remainingMs % 1000;
        
        setState(() {
           _countdownSeconds = remainingSeconds;
        });

        _countdownTimer = Timer(Duration(milliseconds: firstTickMs == 0 ? 1000 : firstTickMs), () {
          if (_isPaused) return;
          if (_countdownSeconds > 1) {
             setState(() {
              _countdownSeconds--;
            });
          }
          _countdownTimer =
              Timer.periodic(const Duration(seconds: 1), (timer) {
            if (_countdownSeconds > 1) {
              setState(() {
                _countdownSeconds--;
              });
            } else {
              timer.cancel();
            }
          });
        });
      }
    });
  }


  // --- MODIFIED: This function now asks for mood AFTER ---
  Future<void> _endSession() async {
    // 1. Stop all timers
    _controller.stop();
    _stepTimer?.cancel();
    _countdownTimer?.cancel();
    _stepStopwatch.stop();
    _audioPlayer.stop();
    _sessionStopwatch.stop();

    final int totalSeconds = _sessionStopwatch.elapsed.inSeconds;
    
    // 2. Ask for the "after" mood
    final moodAfter = await showModalBottomSheet<String>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (ctx) => const MoodPickerSheet(
        title: 'How are you feeling now?',
      ),
    );

    // 3. If they picked a mood, save everything and exit
    if (moodAfter != null && context.mounted) {
      // We have all 4 pieces of data now
      await _firestoreService.logPractice(
        widget.exerciseType,
        totalSeconds,
        widget.moodBefore, // The mood passed from the previous screen
        moodAfter,          // The mood just selected
      );

      // Pop the animation screen
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ... (The build method is 100% unchanged)
    
    if (_steps.isEmpty) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final step = _steps[_currentStepIndex];
    final label = step['label'] as String;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.grey),
          onPressed: _endSession, // <-- MODIFIED
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            AnimatedBuilder(
              animation: _sizeAnimation,
              builder: (context, child) {
                return Container(
                  width: _sizeAnimation.value,
                  height: _sizeAnimation.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Colors.blue.shade200,
                        Colors.blue.shade400,
                      ],
                      stops: const [0.5, 1.0],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            Text(
              label,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$_countdownSeconds',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w200,
                color: Colors.grey[700],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 40.0), 
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    iconSize: 64.0,
                    icon: Icon(
                      _isPaused
                          ? Icons.play_circle_filled
                          : Icons.pause_circle_filled,
                      color: Colors.blue.shade600,
                    ),
                    onPressed: _togglePause,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _endSession, // <-- MODIFIED
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.grey[600],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      'End Session',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}