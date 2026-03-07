import 'package:flutter/material.dart';

class NotificationSettings {
  final bool enabled;
  final bool weeklyReminderEnabled;
  final int weeklyReminderDay; // 1 = Monday, 7 = Sunday
  final TimeOfDay weeklyReminderTime;
  final bool milestoneNotificationsEnabled;
  final bool smartRemindersEnabled;

  NotificationSettings({
    this.enabled = true,
    this.weeklyReminderEnabled = true,
    this.weeklyReminderDay = 7, // Default: Sunday
    this.weeklyReminderTime = const TimeOfDay(hour: 18, minute: 0), // Default: 6 PM
    this.milestoneNotificationsEnabled = true,
    this.smartRemindersEnabled = true,
  });

  NotificationSettings copyWith({
    bool? enabled,
    bool? weeklyReminderEnabled,
    int? weeklyReminderDay,
    TimeOfDay? weeklyReminderTime,
    bool? milestoneNotificationsEnabled,
    bool? smartRemindersEnabled,
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      weeklyReminderEnabled: weeklyReminderEnabled ?? this.weeklyReminderEnabled,
      weeklyReminderDay: weeklyReminderDay ?? this.weeklyReminderDay,
      weeklyReminderTime: weeklyReminderTime ?? this.weeklyReminderTime,
      milestoneNotificationsEnabled: milestoneNotificationsEnabled ?? this.milestoneNotificationsEnabled,
      smartRemindersEnabled: smartRemindersEnabled ?? this.smartRemindersEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'weeklyReminderEnabled': weeklyReminderEnabled,
      'weeklyReminderDay': weeklyReminderDay,
      'weeklyReminderTimeHour': weeklyReminderTime.hour,
      'weeklyReminderTimeMinute': weeklyReminderTime.minute,
      'milestoneNotificationsEnabled': milestoneNotificationsEnabled,
      'smartRemindersEnabled': smartRemindersEnabled,
    };
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] ?? true,
      weeklyReminderEnabled: json['weeklyReminderEnabled'] ?? true,
      weeklyReminderDay: json['weeklyReminderDay'] ?? 7,
      weeklyReminderTime: TimeOfDay(
        hour: json['weeklyReminderTimeHour'] ?? 18,
        minute: json['weeklyReminderTimeMinute'] ?? 0,
      ),
      milestoneNotificationsEnabled: json['milestoneNotificationsEnabled'] ?? true,
      smartRemindersEnabled: json['smartRemindersEnabled'] ?? true,
    );
  }

  /// Get day name from day number
  static String getDayName(int day) {
    switch (day) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Sunday';
    }
  }

  /// Format time for display
  String formatTime(BuildContext context) {
    return weeklyReminderTime.format(context);
  }
}
