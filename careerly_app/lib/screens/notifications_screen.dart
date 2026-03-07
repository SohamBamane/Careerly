import 'package:flutter/material.dart';
import '../models/notification_settings.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationSettings _settings = NotificationSettings();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await NotificationService.getSettings();
    if (mounted) {
      setState(() {
        _settings = settings;
        _isLoading = false;
      });
    }
  }

  Future<void> _saveSettings() async {
    await NotificationService.saveSettings(_settings);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notification settings saved'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _updateSettings(NotificationSettings newSettings) {
    setState(() {
      _settings = newSettings;
    });
    _saveSettings();
  }

  Future<void> _selectReminderDay() async {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Reminder Day'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(7, (index) {
            final dayNumber = index + 1;
            final isSelected = _settings.weeklyReminderDay == dayNumber;
            return ListTile(
              title: Text(days[index]),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.blue)
                  : const Icon(Icons.circle_outlined),
              onTap: () {
                _updateSettings(_settings.copyWith(weeklyReminderDay: dayNumber));
                Navigator.pop(context);
              },
            );
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Future<void> _selectReminderTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _settings.weeklyReminderTime,
    );

    if (time != null) {
      _updateSettings(_settings.copyWith(weeklyReminderTime: time));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Reminders'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Master toggle
                  _buildSection(
                    title: 'Notifications',
                    icon: Icons.notifications,
                    isDark: isDark,
                    child: SwitchListTile(
                      title: const Text('Enable Notifications'),
                      subtitle: const Text('Receive reminders and celebration alerts'),
                      value: _settings.enabled,
                      onChanged: (value) {
                        _updateSettings(_settings.copyWith(enabled: value));
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Weekly reminder section
                  _buildSection(
                    title: 'Weekly Progress Reminder',
                    icon: Icons.calendar_today,
                    isDark: isDark,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Weekly Reminder'),
                          subtitle: const Text('Get reminded to log your weekly progress'),
                          value: _settings.weeklyReminderEnabled,
                          onChanged: _settings.enabled
                              ? (value) {
                                  _updateSettings(_settings.copyWith(
                                    weeklyReminderEnabled: value,
                                  ));
                                }
                              : null,
                        ),
                        if (_settings.weeklyReminderEnabled && _settings.enabled) ...[
                          const Divider(),
                          ListTile(
                            title: const Text('Reminder Day'),
                            subtitle: Text(
                              NotificationSettings.getDayName(_settings.weeklyReminderDay),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _selectReminderDay,
                          ),
                          ListTile(
                            title: const Text('Reminder Time'),
                            subtitle: Text(_settings.weeklyReminderTime.format(context)),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: _selectReminderTime,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Milestone celebrations section
                  _buildSection(
                    title: 'Milestone Celebrations',
                    icon: Icons.celebration,
                    isDark: isDark,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Milestone Notifications'),
                          subtitle: const Text(
                            'Celebrate when you complete stages, reach 50%, and more',
                          ),
                          value: _settings.milestoneNotificationsEnabled,
                          onChanged: _settings.enabled
                              ? (value) {
                                  _updateSettings(_settings.copyWith(
                                    milestoneNotificationsEnabled: value,
                                  ));
                                }
                              : null,
                        ),
                        if (_settings.milestoneNotificationsEnabled && _settings.enabled)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildMilestoneItem('🎯', 'First skill completed'),
                                _buildMilestoneItem('🏆', 'Stage completed'),
                                _buildMilestoneItem('🌟', '50% roadmap complete'),
                                _buildMilestoneItem('🎉', 'Roadmap completed'),
                                _buildMilestoneItem('⏱️', 'Hours milestones (10, 25, 50, 100h)'),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Smart reminders section
                  _buildSection(
                    title: 'Smart Reminders',
                    icon: Icons.auto_awesome,
                    isDark: isDark,
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text('Smart Reminders'),
                          subtitle: const Text(
                            'Get personalized reminders based on your learning pace',
                          ),
                          value: _settings.smartRemindersEnabled,
                          onChanged: _settings.enabled
                              ? (value) {
                                  _updateSettings(_settings.copyWith(
                                    smartRemindersEnabled: value,
                                  ));
                                }
                              : null,
                        ),
                        if (_settings.smartRemindersEnabled && _settings.enabled)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.blue.withValues(alpha: 0.1)
                                    : Colors.blue.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.blue.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    color: Colors.blue[400],
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'We\'ll learn your typical learning rhythm and send gentle reminders if you\'ve been away longer than usual.',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark
                                            ? Colors.grey[300]
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required bool isDark,
    required Widget child,
  }) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isDark ? Colors.blue[300] : Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          child,
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
