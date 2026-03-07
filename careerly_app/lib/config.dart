import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get backendHost =>
      dotenv.env['BACKEND_HOST'] ?? 'localhost';

  static int get backendPort =>
      int.tryParse(dotenv.env['BACKEND_PORT'] ?? '8000') ?? 8000;

  static String get apiUrl {
    String host = backendHost;

    // Android Emulator: convert localhost to 10.0.2.2 (the host machine alias)
    if (Platform.isAndroid && host == "localhost") {
      host = "10.0.2.2";
    }

    return "http://$host:$backendPort/api";
  }

  static const appName = "Careerly";
  static const appVersion = "1.0.0";

  static const animationDuration = Duration(milliseconds: 300);

  static const defaultWeeklyHours = 10;
  static const defaultTimelineMonths = 6;

  static const minWeeklyHours = 1;
  static const maxWeeklyHours = 40;

  static const minTimelineMonths = 1;
  static const maxTimelineMonths = 24;
}
