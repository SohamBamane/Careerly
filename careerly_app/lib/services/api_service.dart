import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../config.dart';
import '../utils/ip_detector.dart';

class ApiService {
  static String? _baseUrl;
  static String get baseUrl {
    if (_baseUrl != null) return _baseUrl!;
    return AppConfig.apiUrl;
  }

  static Future<void> initializeBaseUrl() async {
    // For Android physical devices, try to detect the local backend IP
    if (Platform.isAndroid && AppConfig.backendHost == "localhost") {
      final detectedIp = await IpDetector.getLocalIp();
      if (detectedIp != null && !detectedIp.startsWith("127.")) {
        // Only use detected IP if it's not loopback
        developer.log("🔹 Detected local IP: $detectedIp");
        _baseUrl = "http://$detectedIp:${AppConfig.backendPort}/api";
        return;
      }
    }
    _baseUrl = AppConfig.apiUrl;
  }

  static const Duration requestTimeout = Duration(seconds: 10);

  /// ✅ Login
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/auth/login");
    developer.log("🔹 Sending login request to $url");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "password": password}),
      ).timeout(requestTimeout);

      developer.log("🔹 Response status: ${response.statusCode}");
      developer.log("🔹 Response body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } on TimeoutException catch (e) {
      developer.log("🔹 Request timeout: $e");
      return null;
    } catch (e) {
      developer.log("🔹 Error: $e");
      return null;
    }
  }

  /// ✅ Register
  static Future<Map<String, dynamic>?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/auth/register"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"name": name, "email": email, "password": password}),
      ).timeout(requestTimeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      developer.log("🔹 Register error: $e");
      return null;
    }
  }

  /// ✅ Get user profile
  static Future<Map<String, dynamic>?> getProfile() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/auth/me"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  /// ✅ Get user profile (alias for getProfile)
  static Future<Map<String, dynamic>?> getUserProfile() async {
    return getProfile();
  }

  /// ✅ Update user profile
  static Future<bool> updateUserProfile(Map<String, dynamic> updates) async {
    final token = await AuthService.getToken();
    final response = await http.patch(
      Uri.parse("$baseUrl/auth/profile"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(updates),
    );

    developer.log('🔹 Update profile response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Change password
  static Future<bool> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.patch(
      Uri.parse("$baseUrl/auth/change-password"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "oldPassword": oldPassword,
        "newPassword": newPassword,
      }),
    );

    developer.log('🔹 Change password response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Upload profile photo
  static Future<Map<String, dynamic>?> uploadProfilePhoto(String filePath) async {
    try {
      final token = await AuthService.getToken();
      var request = http.MultipartRequest(
        'PATCH',
        Uri.parse("$baseUrl/auth/profile-photo"),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.files.add(
        await http.MultipartFile.fromPath('profilePhoto', filePath),
      );

      var response = await request.send();
      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        return jsonDecode(responseBody);
      }
      return null;
    } catch (e) {
      developer.log('🔹 Photo upload error: $e');
      return null;
    }
  }

  /// ✅ Generate Roadmap
  static Future<Map<String, dynamic>?> generateRoadmap(
    String careerGoal,
    List<String> priorSkills,
    int weeklyHours,
    int timelineMonths, {
    String experienceLevel = 'Beginner',
  }) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse("$baseUrl/roadmaps/generate"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "careerGoal": careerGoal,
        "priorSkills": priorSkills,
        "weeklyHours": weeklyHours,
        "timelineMonths": timelineMonths,
        "experienceLevel": experienceLevel,
      }),
    );

    developer.log(
      "🔹 Generate roadmap response: ${response.statusCode} - ${response.body}",
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      // Return the roadmap data from the response
      return data['roadmap'] ?? data;
    }

    // If there's an error message in the response, throw it
    if (response.statusCode >= 400) {
      final data = jsonDecode(response.body);
      throw data['error'] ?? 'Failed to generate roadmap';
    }

    return null;
  }

  /// ✅ Update skill progress
  static Future<bool> updateSkillProgress(
    String roadmapId,
    String skillId,
    bool completed,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.patch(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"completed": completed}),
    );

    return response.statusCode == 200;
  }

  /// ✅ Fetch AI-generated quiz questions for a skill
  static Future<List<Map<String, dynamic>>> fetchSkillQuiz(
    String roadmapId,
    String skillId,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/quiz"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final questions = data['questions'] as List<dynamic>;
      return questions.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load quiz: ${response.body}');
  }

  /// ✅ Get user statistics
  static Future<Map<String, dynamic>?> getUserStats() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/user/stats"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['stats'] ?? {};
    }
    return null;
  }

  /// ✅ Get user's roadmaps
  static Future<List<dynamic>?> getMyRoadmaps() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/roadmaps/mine"),
      headers: {"Authorization": "Bearer $token"},
    );

    developer.log('🔹 /roadmaps/mine response status: ${response.statusCode}');
    developer.log('🔹 /roadmaps/mine response body: ${response.body}');

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        final roadmaps = data['roadmaps'] ?? [];
        developer.log('🔹 Parsed roadmaps count: ${roadmaps.length}');
        if (roadmaps.isNotEmpty) {
          developer.log('🔹 First roadmap: ${roadmaps[0]}');
        }
        return roadmaps;
      } catch (e) {
        developer.log('❌ Error parsing roadmaps: $e');
        return null;
      }
    } else {
      developer.log('❌ Error: ${response.statusCode}');
      return [];
    }
  }

  /// ✅ Delete roadmap
  static Future<bool> deleteRoadmap(String roadmapId) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse("$baseUrl/roadmaps/$roadmapId"),
      headers: {"Authorization": "Bearer $token"},
    );

    developer.log('🔹 Delete roadmap response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Delete account
  static Future<bool> deleteAccount() async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse("$baseUrl/auth/account"),
      headers: {"Authorization": "Bearer $token"},
    );

    developer.log('🔹 Delete account response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Add resource to skill
  static Future<bool> addResource(
    String roadmapId,
    String skillId,
    String title,
    String url,
    String type,
    String? description,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/resources"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "title": title,
        "url": url,
        "type": type,
        "description": description ?? "",
      }),
    );

    developer.log('🔹 Add resource response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Update resource
  static Future<bool> updateResource(
    String roadmapId,
    String skillId,
    String resourceId, {
    String? title,
    String? url,
    String? type,
    String? description,
    bool? favorite,
    bool? used,
  }) async {
    final token = await AuthService.getToken();
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (url != null) body['url'] = url;
    if (type != null) body['type'] = type;
    if (description != null) body['description'] = description;
    if (favorite != null) body['favorite'] = favorite;
    if (used != null) body['used'] = used;

    final response = await http.patch(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/resources/$resourceId"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    developer.log('🔹 Update resource response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Delete resource
  static Future<bool> deleteResource(
    String roadmapId,
    String skillId,
    String resourceId,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/resources/$resourceId"),
      headers: {"Authorization": "Bearer $token"},
    );

    developer.log('🔹 Delete resource response: ${response.statusCode}');
    return response.statusCode == 200;
  }

  /// ✅ Get suggested resources for a skill
  static Future<Map<String, dynamic>?> getSuggestedResources(
    String roadmapId,
    String skillId,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/suggested-resources"),
      headers: {"Authorization": "Bearer $token"},
    );

    developer.log('🔹 Get suggested resources response: ${response.statusCode}');
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  /// ✅ Add YouTube video to skill
  static Future<bool> addSuggestedResource(
    String roadmapId,
    String skillId,
    String title,
    String videoId,
    String channel,
    String? description,
    String? duration,
    String? level,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse("$baseUrl/roadmaps/$roadmapId/skills/$skillId/add-resource"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "title": title,
        "videoId": videoId,
        "channel": channel,
        "description": description ?? "",
        "duration": duration ?? "",
        "level": level ?? "Intermediate",
      }),
    );

    developer.log('🔹 Add YouTube video response: ${response.statusCode}');
    return response.statusCode == 200;
  }
}
