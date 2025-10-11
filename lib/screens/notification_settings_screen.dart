import 'package:flutter/material.dart';
import '../services/notification_service.dart';
import '../utils/app_colors.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        backgroundColor: AppColors.lightBeige,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Positive Affirmations',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Receive uplifting messages throughout your day to boost your mental wellness.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            
            // Enable/Disable Switch
            SwitchListTile(
              title: const Text('Enable Notifications'),
              subtitle: const Text('Turn on positive affirmations'),
              value: _notificationsEnabled,
              onChanged: _isLoading ? null : (value) {
                setState(() {
                  _notificationsEnabled = value;
                  if (!value) {
                    _selectedFrequency = 'none';
                    _stopNotifications();
                  }
                });
              },
              activeColor: AppColors.darkGreen,
            ),
            
            const Divider(),
            
            // Frequency Selection
            const Text(
              'Frequency',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            ..._frequencyOptions.entries.map((option) {
              return RadioListTile<String>(
                title: Text(option.value),
                value: option.key,
                groupValue: _selectedFrequency,
                onChanged: !_notificationsEnabled || _isLoading ? null : (value) {
                  setState(() {
                    _selectedFrequency = value!;
                  });
                  _updateNotificationFrequency(value!);
                },
                activeColor: AppColors.darkGreen,
              );
            }).toList(),
            
            const Spacer(),
            
            // Test Notification Button
            if (_notificationsEnabled)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _testNotification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.darkGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Test Notification'),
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
                : 'Notifications scheduled: ${_frequencyOptions[frequency]}'
            ),
            backgroundColor: AppColors.darkGreen,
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
          const SnackBar(
            content: Text('All notifications stopped'),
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
