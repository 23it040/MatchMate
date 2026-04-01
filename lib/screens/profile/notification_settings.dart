import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/constants.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool pushNotificationsEnabled = true;
  bool matchRemindersEnabled = true;
  bool playerPerformanceUpdatesEnabled = true;
  bool emailNotificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      pushNotificationsEnabled = prefs.getBool('pushNotifications') ?? true;
      matchRemindersEnabled = prefs.getBool('matchReminders') ?? true;
      playerPerformanceUpdatesEnabled = prefs.getBool('playerPerformanceUpdates') ?? true;
      emailNotificationsEnabled = prefs.getBool('emailNotifications') ?? true;
    });
  }

  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Settings'),
        centerTitle: true,
        backgroundColor: AppConstants.primaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSettingsTile(
            title: 'Push Notifications',
            subtitle: 'Receive instant updates on your device',
            value: pushNotificationsEnabled,
            onChanged: (value) {
              setState(() => pushNotificationsEnabled = value);
              _savePreference('pushNotifications', value);
            },
          ),
          _buildSettingsTile(
            title: 'Match Reminders',
            subtitle: 'Get notified when it\'s time for your match',
            value: matchRemindersEnabled,
            onChanged: (value) {
              setState(() => matchRemindersEnabled = value);
              _savePreference('matchReminders', value);
            },
          ),
          _buildSettingsTile(
            title: 'Player Performance Updates',
            subtitle: 'Notifications about your player statistics',
            value: playerPerformanceUpdatesEnabled,
            onChanged: (value) {
              setState(() => playerPerformanceUpdatesEnabled = value);
              _savePreference('playerPerformanceUpdates', value);
            },
          ),
          _buildSettingsTile(
            title: 'Email Notifications',
            subtitle: 'Receive updates via email',
            value: emailNotificationsEnabled,
            onChanged: (value) {
              setState(() => emailNotificationsEnabled = value);
              _savePreference('emailNotifications', value);
            },
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Your email: 23IT040@charusat.edu.in',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
        activeColor: AppConstants.primaryColor,
      ),
    );
  }
}
