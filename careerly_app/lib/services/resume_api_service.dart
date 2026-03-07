import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../config.dart';
import '../models/resume_model.dart';

class ResumeApiService {
  static String get baseUrl => AppConfig.apiUrl;

  /// Get all resumes for the current user
  static Future<List<Resume>> getMyResumes() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/resume/mine'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['resumes'] as List<dynamic>)
          .map((r) => Resume.fromJson(r))
          .toList();
    }
    return [];
  }

  /// Create a new resume, returns created Resume or null
  static Future<Resume?> createResume(Resume resume) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/resume'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(resume.toJson()),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Resume.fromJson(data['resume']);
    }
    return null;
  }

  /// Get a single resume by id
  static Future<Resume?> getResume(String id) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/resume/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Resume.fromJson(data['resume']);
    }
    return null;
  }

  /// Update an existing resume, returns updated Resume or null
  static Future<Resume?> updateResume(String id, Resume resume) async {
    final token = await AuthService.getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/resume/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(resume.toJson()),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return Resume.fromJson(data['resume']);
    }
    return null;
  }

  /// Delete a resume, returns true on success
  static Future<bool> deleteResume(String id) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/resume/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response.statusCode == 200;
  }

  /// Upload a PDF file and get back extracted text for pre-filling.
  /// Throws a [Exception] with a user-readable message on failure.
  static Future<String> parsePdfResume(String filePath) async {
    final token = await AuthService.getToken();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/resume/parse-pdf'),
    );
    request.headers['Authorization'] = 'Bearer $token';
    request.files.add(await http.MultipartFile.fromPath('resume', filePath));

    http.StreamedResponse streamedResponse;
    try {
      streamedResponse = await request.send()
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw Exception('Could not reach the server. Check your connection.');
    }

    final body = await streamedResponse.stream.bytesToString();
    final data = jsonDecode(body) as Map<String, dynamic>;

    if (streamedResponse.statusCode == 200) {
      return data['extractedText'] as String;
    }

    // Surface the server-provided error message
    final serverMsg = data['error'] as String? ?? 'Unknown error';
    throw Exception(serverMsg);
  }

  /// AI suggestions for resume sections.
  ///
  /// [type] must be one of: 'summary', 'bullets', 'skills', 'projectDescription'
  /// [context] is a map with section-specific fields:
  ///   - summary: { name, role, skills, experienceCount }
  ///   - bullets: { role, company, techStack }
  ///   - skills: { role, existingSkills }
  ///   - projectDescription: { projectName, techStack }
  ///
  /// Returns the raw result (`String` or `List<dynamic>`) or null on failure.
  static Future<dynamic> aiSuggest(String type, Map<String, dynamic> context) async {
    final token = await AuthService.getToken();
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/resume/ai-suggest'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'type': type, 'context': context}),
      ).timeout(const Duration(seconds: 35));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['result'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
