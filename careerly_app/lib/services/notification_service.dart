import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/notification_settings.dart';

/// Type alias for timezone DateTime
typedef TZDateTime = tz.TZDateTime;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  
  static const String _settingsKey = 'notification_settings';
  static const String _lastProgressLogKey = 'last_progress_log';
  static const String _lastMilestoneKey = 'last_milestone_celebration';
  static const String _learningPaceKey = 'learning_pace_data';

  // Notification channel IDs
  static const String _weeklyReminderChannelId = 'weekly_reminder';
  static const String _milestoneChannelId = 'milestone_celebration';
  static const String _smartReminderChannelId = 'smart_reminder';

  /// Initialize notification service
  static Future<void> init() async {
    // Initialize timezone data
    tz_data.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for iOS (skip on web)
    try {
      if (Platform.isIOS || Platform.isMacOS) {
        await _notifications
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (e) {
      // Platform checks don't work on web, skip notification setup
      debugPrint('Skipping platform-specific notification setup: $e');
    }

    // Request permissions for Android 13+ (skip on web)
    try {
      if (Platform.isAndroid) {
        await _notifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (e) {
      // Platform checks don't work on web, skip notification setup
      debugPrint('Skipping Android notification setup: $e');
    }

    // Schedule notifications based on saved settings
    await _scheduleFromSettings();
  }

  /// Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - can navigate to specific screens
    debugPrint('Notification tapped: ${response.payload}');
  }

  /// Get notification settings
  static Future<NotificationSettings> getSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_settingsKey);
    if (data != null) {
      return NotificationSettings.fromJson(jsonDecode(data));
    }
    return NotificationSettings(); // Return defaults
  }

  /// Save notification settings
  static Future<void> saveSettings(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
    await _scheduleFromSettings();
  }

  /// Schedule notifications based on current settings
  static Future<void> _scheduleFromSettings() async {
    final settings = await getSettings();
    
    // Cancel all existing scheduled notifications
    await _notifications.cancelAll();

    if (!settings.enabled) return;

    // Schedule weekly reminder
    if (settings.weeklyReminderEnabled) {
      await _scheduleWeeklyReminder(settings.weeklyReminderDay, settings.weeklyReminderTime);
    }
  }

  /// Schedule weekly progress reminder
  static Future<void> _scheduleWeeklyReminder(int dayOfWeek, TimeOfDay time) async {
    // Find next occurrence of the specified day
    final now = DateTime.now();
    int daysUntilTarget = (dayOfWeek - now.weekday) % 7;
    if (daysUntilTarget == 0 && 
        (now.hour > time.hour || (now.hour == time.hour && now.minute >= time.minute))) {
      daysUntilTarget = 7;
    }
    
    final scheduledDate = DateTime(
      now.year,
      now.month,
      now.day + daysUntilTarget,
      time.hour,
      time.minute,
    );

    await _notifications.zonedSchedule(
      1, // Notification ID for weekly reminder
      '📊 Time to Log Your Progress!',
      'How did your learning go this week? Track your progress to stay motivated!',
      _convertToTZDateTime(scheduledDate),
      NotificationDetails(
        android: AndroidNotificationDetails(
          _weeklyReminderChannelId,
          'Weekly Reminders',
          channelDescription: 'Weekly reminders to log your learning progress',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'weekly_reminder',
    );
  }

  /// Show milestone celebration notification
  static Future<void> showMilestoneCelebration({
    required String title,
    required String message,
    required MilestoneType type,
  }) async {
    final settings = await getSettings();
    if (!settings.enabled || !settings.milestoneNotificationsEnabled) return;

    // Check if we recently showed this milestone
    final prefs = await SharedPreferences.getInstance();
    final lastMilestone = prefs.getString(_lastMilestoneKey);
    final milestoneKey = '${type.name}_${DateTime.now().toIso8601String().split('T')[0]}';
    
    if (lastMilestone == milestoneKey) return; // Already shown today
    
    await prefs.setString(_lastMilestoneKey, milestoneKey);

    String emoji = _getMilestoneEmoji(type);
    
    await _notifications.show(
      100 + type.index, // Unique ID for each milestone type
      '$emoji $title',
      message,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _milestoneChannelId,
          'Milestone Celebrations',
          channelDescription: 'Celebrate your learning milestones',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(message),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: 'milestone_${type.name}',
    );
  }

  /// Get emoji for milestone type
  static String _getMilestoneEmoji(MilestoneType type) {
    switch (type) {
      case MilestoneType.firstSkillCompleted:
        return '🎯';
      case MilestoneType.stageCompleted:
        return '🏆';
      case MilestoneType.halfwayDone:
        return '🌟';
      case MilestoneType.roadmapCompleted:
        return '🎉';
      case MilestoneType.streakAchieved:
        return '🔥';
      case MilestoneType.hoursLogged:
        return '⏱️';
    }
  }

  /// Check and trigger milestone celebrations
  static Future<void> checkMilestones({
    required int completedSkills,
    required int totalSkills,
    required int completedStages,
    required int totalStages,
    required int hoursLogged,
  }) async {
    // First skill completed
    if (completedSkills == 1) {
      await showMilestoneCelebration(
        title: 'First Skill Completed!',
        message: 'Congratulations on completing your first skill! Keep up the great work!',
        type: MilestoneType.firstSkillCompleted,
      );
    }

    // Stage completed
    if (completedStages > 0 && totalStages > 0) {
      final previousStages = await _getPreviousStageCount();
      if (completedStages > previousStages) {
        await showMilestoneCelebration(
          title: 'Stage $completedStages Completed!',
          message: 'Amazing progress! You\'ve completed Stage $completedStages of $totalStages. Keep going!',
          type: MilestoneType.stageCompleted,
        );
        await _savePreviousStageCount(completedStages);
      }
    }

    // 50% done
    if (totalSkills > 0) {
      final percentage = (completedSkills / totalSkills) * 100;
      if (percentage >= 50 && percentage < 60) {
        await showMilestoneCelebration(
          title: 'Halfway There!',
          message: 'You\'ve completed 50% of your roadmap! The finish line is in sight!',
          type: MilestoneType.halfwayDone,
        );
      }

      // Roadmap completed
      if (percentage >= 100) {
        await showMilestoneCelebration(
          title: 'Roadmap Completed! 🎊',
          message: 'Incredible achievement! You\'ve completed your entire career roadmap!',
          type: MilestoneType.roadmapCompleted,
        );
      }
    }

    // Hours milestones (10, 25, 50, 100 hours)
    final hourMilestones = [10, 25, 50, 100, 200];
    for (final milestone in hourMilestones) {
      if (hoursLogged >= milestone) {
        final previousHours = await _getPreviousHoursLogged();
        if (previousHours < milestone) {
          await showMilestoneCelebration(
            title: '$milestone Hours of Learning!',
            message: 'You\'ve dedicated $milestone hours to your career growth. Amazing dedication!',
            type: MilestoneType.hoursLogged,
          );
          await _savePreviousHoursLogged(hoursLogged);
          break;
        }
      }
    }
  }

  /// Smart reminder based on learning pace
  static Future<void> checkAndSendSmartReminder() async {
    final settings = await getSettings();
    if (!settings.enabled || !settings.smartRemindersEnabled) return;

    final prefs = await SharedPreferences.getInstance();
    final lastLog = prefs.getInt(_lastProgressLogKey);
    
    if (lastLog == null) return;

    final lastLogDate = DateTime.fromMillisecondsSinceEpoch(lastLog);
    final daysSinceLastLog = DateTime.now().difference(lastLogDate).inDays;

    // Get user's typical learning pace
    final paceData = prefs.getString(_learningPaceKey);
    int typicalDaysBetweenLogs = 3; // Default

    if (paceData != null) {
      final pace = jsonDecode(paceData);
      typicalDaysBetweenLogs = pace['avgDaysBetweenLogs'] ?? 3;
    }

    // If user hasn't logged progress for longer than their typical pace
    if (daysSinceLastLog >= typicalDaysBetweenLogs + 2) {
      await _notifications.show(
        200, // Smart reminder notification ID
        '👋 We Miss You!',
        'It\'s been $daysSinceLastLog days since your last progress update. Ready to continue your learning journey?',
        NotificationDetails(
          android: AndroidNotificationDetails(
            _smartReminderChannelId,
            'Smart Reminders',
            channelDescription: 'Personalized reminders based on your learning pace',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: 'smart_reminder',
      );
    }
  }

  /// Update learning pace data
  static Future<void> logProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastLog = prefs.getInt(_lastProgressLogKey);

    if (lastLog != null) {
      final daysBetween = 
          DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(lastLog)).inDays;
      
      // Update pace data
      final paceData = prefs.getString(_learningPaceKey);
      List<int> recentIntervals = [];
      
      if (paceData != null) {
        final pace = jsonDecode(paceData);
        recentIntervals = List<int>.from(pace['recentIntervals'] ?? []);
      }
      
      recentIntervals.add(daysBetween);
      if (recentIntervals.length > 10) {
        recentIntervals.removeAt(0); // Keep only last 10 intervals
      }
      
      final avgDays = recentIntervals.isNotEmpty 
          ? (recentIntervals.reduce((a, b) => a + b) / recentIntervals.length).round()
          : 3;
      
      await prefs.setString(_learningPaceKey, jsonEncode({
        'recentIntervals': recentIntervals,
        'avgDaysBetweenLogs': avgDays,
      }));
    }

    await prefs.setInt(_lastProgressLogKey, now);
  }

  /// Helper methods for milestone tracking
  static Future<int> _getPreviousStageCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('previous_stage_count') ?? 0;
  }

  static Future<void> _savePreviousStageCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('previous_stage_count', count);
  }

  static Future<int> _getPreviousHoursLogged() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('previous_hours_logged') ?? 0;
  }

  static Future<void> _savePreviousHoursLogged(int hours) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('previous_hours_logged', hours);
  }

  /// Convert DateTime to TZDateTime for scheduling
  static TZDateTime _convertToTZDateTime(DateTime dateTime) {
    return TZDateTime.from(dateTime, tz.local);
  }

  /// Cancel all notifications
  static Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }

  /// Show immediate test notification
  static Future<void> showTestNotification() async {
    await _notifications.show(
      999,
      '🔔 Test Notification',
      'Notifications are working correctly!',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _weeklyReminderChannelId,
          'Weekly Reminders',
          channelDescription: 'Weekly reminders to log your learning progress',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}

/// Milestone types for celebration notifications
enum MilestoneType {
  firstSkillCompleted,
  stageCompleted,
  halfwayDone,
  roadmapCompleted,
  streakAchieved,
  hoursLogged,
}
