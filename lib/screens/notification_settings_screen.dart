// lib/screens/notification_settings_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/notification_service.dart';
import '../utils/app_colors.dart'; // keep if other colors are used elsewhere

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _notificationsEnabled = false;
  String _selectedFrequency = 'none';
  bool _isLoading = false;

  final Map<String, String> _frequencyOptions = {
    'none': 'Disabled',
    'test': '10 Seconds (Testing)',
    'hourly': 'Every Hour',
    '3hourly': 'Every 3 Hours',
    'daily': 'Daily',
  };

  // Theme values to match the rest of the app (Home / Toolkit / Profile)
  static const Color _bg = Color(0xFFFDFDFD);
  static const Color _accentBg = Color(0xFFE3F2FD);
  static const Color _accent = Color(0xFF1565C0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: Text(
          'Notification Settings',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        backgroundColor: _bg,
        foregroundColor: Colors.black87,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Positive Affirmations',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Receive uplifting messages throughout your day to boost your mental wellness.',
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Colors.grey[700],
                height: 1.35,
              ),
            ),
            const SizedBox(height: 28),

            // Card-like container for switch (nice visual block)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SwitchListTile(
                title: Text(
                  'Enable Notifications',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                subtitle: Text(
                  'Turn on positive affirmations',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
                value: _notificationsEnabled,
                onChanged: _isLoading
                    ? null
                    : (value) {
                        setState(() {
                          _notificationsEnabled = value;
                          if (!value) {
                            _selectedFrequency = 'none';
                            _stopNotifications();
                          }
                        });
                      },
                activeColor: _accent,
                contentPadding: EdgeInsets.zero,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Frequency',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),

            // Frequency Options (radio tiles)
            ..._frequencyOptions.entries.map((option) {
              final bool disabled = !_notificationsEnabled || _isLoading;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                child: RadioListTile<String>(
                  title: Text(
                    option.value,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: disabled ? Colors.grey : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  value: option.key,
                  groupValue: _selectedFrequency,
                  onChanged: disabled
                      ? null
                      : (value) {
                          setState(() {
                            _selectedFrequency = value!;
                          });
                          _updateNotificationFrequency(value!);
                        },
                  activeColor: _accent,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
              );
            }).toList(),

            const Spacer(),

            // Test Notification Button (only visible when enabled)
            if (_notificationsEnabled)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _testNotification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 6,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        )
                      : Text(
                          'Test Notification',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateNotificationFrequency(String frequency) async {
    setState(() => _isLoading = true);

    try {
      // First request permissions if not already granted
      final hasPermission = await NotificationService.instance.requestPermissions();
      if (!hasPermission && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Notification permission required'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _notificationsEnabled = false;
          _selectedFrequency = 'none';
        });
        return;
      }

      // Stop existing notifications
      await NotificationService.instance.stopScheduledNotifications();

      // Start new notifications based on frequency
      switch (frequency) {
        case 'test':
          NotificationService.instance.start10SecondTest();
          break;
        case 'hourly':
          await NotificationService.instance.startHourlyNotifications();
          break;
        case '3hourly':
          await NotificationService.instance.start3HourlyNotifications();
          break;
        case 'daily':
          await NotificationService.instance.startDailyNotifications();
          break;
        case 'none':
        default:
          // Already stopped above
          break;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              frequency == 'none'
                  ? 'Notifications disabled'
                  : 'Notifications scheduled: ${_frequencyOptions[frequency]}',
            ),
            backgroundColor: _accent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _stopNotifications() async {
    setState(() => _isLoading = true);
    try {
      await NotificationService.instance.stopScheduledNotifications();
      NotificationService.instance.stopTestNotifications(); // Stop test notifications too
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('All notifications stopped'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error stopping notifications: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _testNotification() async {
    setState(() => _isLoading = true);
    try {
      await NotificationService.instance.showAffirmationNotification();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notification sent!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sending test notification: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }
}