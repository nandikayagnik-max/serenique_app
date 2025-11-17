import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // --- SERVER CONFIGURATION ---
  // This helps you verify in your logs which project you are targeting
  static const String projectId = 'serenique-f58ce';

  // ======================================================
  // 1. BREATHING EXERCISES LOGGING
  // ======================================================
  Future<void> logPractice(
    String technique,
    int durationInSeconds,
    String moodBefore,
    String moodAfter,
  ) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('practice_log')
          .add({
        'technique': technique,
        'duration_seconds': durationInSeconds,
        'mood_before': moodBefore,
        'mood_after': moodAfter,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await _db.collection('users').doc(user.uid).set({
        'practice_stats': {
          '${technique}_count': FieldValue.increment(1),
          'total_duration_seconds': FieldValue.increment(durationInSeconds),
        },
        'last_practice_technique': technique,
        'last_mood_after': moodAfter,
      }, SetOptions(merge: true));
      
      print("Breathing practice logged to $projectId successfully.");
    } catch (e) {
      print("Error logging breathing: $e");
    }
  }

  // ======================================================
  // 2. GROUNDING TECHNIQUES LOGGING
  // ======================================================
  Future<void> logGroundingSession(String techniqueName, Map<String, String> inputs) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('grounding_log')
          .add({
        'technique': techniqueName,
        'user_inputs': inputs,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await _db.collection('users').doc(user.uid).set({
        'grounding_stats': {
          '${techniqueName}_count': FieldValue.increment(1),
          'total_sessions': FieldValue.increment(1),
        },
        'last_grounding_activity': techniqueName,
        'last_active': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      print("Grounding session logged to $projectId successfully.");
    } catch (e) {
      print("Error logging grounding: $e");
    }
  }

  // ======================================================
  // 3. MINDFULNESS MEDITATION LOGGING
  // ======================================================
  Future<void> logMeditationSession(String technique, int durationMinutes) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('meditation_log')
          .add({
        'technique': technique,
        'duration_minutes': durationMinutes,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await _db.collection('users').doc(user.uid).set({
        'meditation_stats': {
          '${technique}_count': FieldValue.increment(1),
          'total_minutes_meditated': FieldValue.increment(durationMinutes),
        },
        'last_meditation_technique': technique,
        'last_active': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      print("Meditation logged to $projectId successfully.");
    } catch (e) {
      print("Error logging meditation: $e");
    }
  }

  // ======================================================
  // 4. BODY RELAXATION LOGGING
  // ======================================================
  Future<void> logBodyRelaxation(String toolName, Map<String, dynamic> data, String moodAfter) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      await _db
          .collection('users')
          .doc(user.uid)
          .collection('body_relaxation_log')
          .add({
        'tool': toolName,
        'data': data, 
        'mood_after': moodAfter,
        'timestamp': FieldValue.serverTimestamp(),
      });

      await _db.collection('users').doc(user.uid).set({
        'body_relaxation_stats': {
          'total_sessions': FieldValue.increment(1),
          '${toolName.replaceAll(" ", "_").toLowerCase()}_count': FieldValue.increment(1),
        },
        'last_body_tool': toolName,
        'last_active': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      
      print("Body relaxation session logged to $projectId successfully.");
    } catch (e) {
      print("Error logging body relaxation: $e");
    }
  }

  // ======================================================
  // 5. EMERGENCY CALM LOGGING
  // ======================================================
  Future<void> logEmergencyTrigger(String reason, String techniqueLaunched) async {
    final User? user = _auth.currentUser;
    if (user == null) return;

    try {
      await _db.collection('users').doc(user.uid).collection('emergency_log').add({
        'trigger_reason': reason,
        'technique_launched': techniqueLaunched,
        'timestamp': FieldValue.serverTimestamp(),
      });
       print("Emergency trigger logged to $projectId.");
    } catch (e) {
      print("Error logging emergency: $e");
    }
  }
}