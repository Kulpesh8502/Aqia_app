import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/interview_report.dart';
import '../models/interview_feedback.dart';

/// Service to call OpenAI API for interview questions, answer evaluation, and report generation.
/// Requires OPENAI_API_KEY in environment or .env. Store key securely.
class OpenAIService {
  static const String _baseUrl = 'https://api.openai.com/v1';
  final String apiKey;
  final String model;

  OpenAIService({
    required this.apiKey,
    this.model = 'gpt-4o-mini',
  });

  /// Generate interview questions based on domain and optional resume context.
  Future<List<String>> generateQuestions({
    required String domain,
    int count = 5,
    String? resumeContext,
  }) async {
    final prompt = '''
You are an expert interviewer. Generate exactly $count interview questions for a $domain role.
${resumeContext != null && resumeContext.isNotEmpty ? 'Consider this candidate background:\n$resumeContext\n' : ''}
Return ONLY a JSON array of $count question strings, no other text. Example: ["Q1?", "Q2?"]
''';
    final content = await _chat(prompt);
    return _parseJsonArray(content);
  }

  /// Evaluate a single answer and return feedback + suggested improvement.
  Future<AnswerEvaluation> evaluateAnswer({
    required String question,
    required String answer,
  }) async {
    final prompt = '''
You are an interview coach. Evaluate this Q&A:

Question: $question
Answer: $answer

Return a JSON object with:
- fluency: number 0-100
- content: number 0-100  
- confidence: number 0-100
- fillerWords: integer count of um, uh, like, you know
- overallFeedback: 1-2 sentence feedback
- suggestions: array of 1-3 improvement tips
- suggestedImprovement: a polished, professional version of the answer (2-4 sentences)

Return ONLY valid JSON, no markdown.
''';
    final content = await _chat(prompt);
    return _parseAnswerEvaluation(content, question, answer);
  }

  /// Generate full interview report from all Q&A and scores.
  Future<InterviewReport> generateReport({
    required String candidateName,
    required List<Map<String, String>> qaPairs,
    required List<AnswerEvaluation> evaluations,
    int wordsPerMinute = 81,
  }) async {
    final qaJson = qaPairs.asMap().entries.map((e) {
      final idx = e.key;
      final ev = idx < evaluations.length ? evaluations[idx] : null;
      return 'Q${idx + 1}: ${e.value["question"]}\nA: ${e.value["answer"]}\nFeedback: ${ev?.feedback.overallFeedback ?? ""}';
    }).join('\n\n');

    final prompt = '''
You are an interview performance analyst. Create a detailed report.

Candidate: $candidateName
Words/min (approx): $wordsPerMinute
Filler words (total): ${evaluations.fold<int>(0, (s, e) => s + e.feedback.fillerWords)}

Q&A and feedback:
$qaJson

Return a JSON object with:
- overallScore: 0-100 (average of categories)
- communicationScore: 0-100
- technicalScore: 0-100  
- problemSolvingScore: 0-100
- behavioralScore: 0-100
- fillerWords: total integer
- speechRecommendation: 1-2 sentences on pace/filler words
- executiveSummary: 2-4 sentences summarizing performance, strengths, areas to improve
- keyStrengths: array of 4 strings (e.g. "Strong technical foundation")
- areasForImprovement: array of 4 strings (e.g. "Rapid speech pace")
- detailedQa: array of objects with questionNumber, question, userResponse, suggestedImprovement

Return ONLY valid JSON.
''';
    final content = await _chat(prompt);
    final json = _parseJsonObject(content);
    json['candidateName'] = candidateName;
    json['wordsPerMinute'] = wordsPerMinute;
    return InterviewReport.fromJson(json);
  }

  Future<String> _chat(String prompt) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': 'You are a helpful assistant. Return only valid JSON when asked.'},
          {'role': 'user', 'content': prompt},
        ],
        'temperature': 0.7,
      }),
    );
    if (response.statusCode != 200) {
      throw Exception('OpenAI API error: ${response.statusCode} - ${response.body}');
    }
    final data = jsonDecode(response.body);
    final content = data['choices']?[0]?['message']?['content']?.toString().trim() ?? '';
    if (content.isEmpty) throw Exception('Empty response from OpenAI');
    return content;
  }

  List<String> _parseJsonArray(String content) {
    String cleaned = content.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
    }
    final list = jsonDecode(cleaned) as List<dynamic>;
    return list.map((e) => e.toString()).toList();
  }

  Map<String, dynamic> _parseJsonObject(String content) {
    String cleaned = content.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '').replaceFirst(RegExp(r'\n?```$'), '');
    }
    return jsonDecode(cleaned) as Map<String, dynamic>;
  }

  AnswerEvaluation _parseAnswerEvaluation(String content, String question, String answer) {
    final map = _parseJsonObject(content);
    return AnswerEvaluation(
      feedback: InterviewFeedback(
        fluency: (map['fluency'] ?? 75).toDouble(),
        content: (map['content'] ?? 75).toDouble(),
        confidence: (map['confidence'] ?? 75).toDouble(),
        fillerWords: map['fillerWords'] ?? 0,
        overallFeedback: map['overallFeedback'] ?? '',
        suggestions: List<String>.from(map['suggestions'] ?? []),
        timestamp: DateTime.now(),
      ),
      suggestedImprovement: map['suggestedImprovement'] ?? '',
    );
  }
}

class AnswerEvaluation {
  final InterviewFeedback feedback;
  final String suggestedImprovement;

  AnswerEvaluation({required this.feedback, required this.suggestedImprovement});
}
