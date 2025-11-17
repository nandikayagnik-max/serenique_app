// lib/widgets/mood_picker_sheet.dart

import 'package:flutter/material.dart';

// List of moods
const List<Map<String, dynamic>> moodOptions = [
  {'emoji': '😠', 'label': 'Stressed'},
  {'emoji': '😟', 'label': 'Anxious'},
  {'emoji': '😐', 'label': 'Neutral'},
  {'emoji': '😌', 'label': 'Calm'},
  {'emoji': '😊', 'label': 'Happy'},
];

/// A simple bottom sheet that asks for a mood and returns the
/// selected mood's label (e.g., "Stressed") via Navigator.pop().
class MoodPickerSheet extends StatelessWidget {
  final String title;

  const MoodPickerSheet({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // Horizontally scrolling list of mood buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: moodOptions.map((mood) {
                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: OutlinedButton.icon(
                    icon: Text(mood['emoji']!,
                        style: const TextStyle(fontSize: 20)),
                    label: Text(mood['label']!),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue.shade700,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () {
                      // This is the key: pop with the selected value
                      Navigator.of(context).pop(mood['label']);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}