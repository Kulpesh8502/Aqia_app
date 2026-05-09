import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/interview_feedback.dart';

class ApiService {
  // Update this with your actual backend URL
  static const String baseUrl = 'https://your-aqia-backend.com/api';
  
  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }
  
  // Get interview question
  Future<String> getQuestion(String userId, String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/questions?userId=$userId&category=$category'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['question'] ?? 'Tell me about yourself.';
      } else {
        throw Exception('Failed to get question: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting question: $e');
    }
  }
  
  // Submit answer and get feedback
  Future<InterviewFeedback> getFeedback(
    String userId,
    String question,
    String answer,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/feedback'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'userId': userId,
          'question': question,
          'answer': answer,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return InterviewFeedback.fromMap(data);
      } else {
        throw Exception('Failed to get feedback: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting feedback: $e');
    }
  }
  
  // Get user progress
  Future<List<Map<String, dynamic>>> getProgress(String userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/progress?userId=$userId'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data['progress'] ?? []);
      } else {
        throw Exception('Failed to get progress: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error getting progress: $e');
    }
  }
}

