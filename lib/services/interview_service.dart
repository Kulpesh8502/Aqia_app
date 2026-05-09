import '../config/api_config.dart';
import '../models/interview_feedback.dart';
import '../models/interview_report.dart';
import '../models/interview_session.dart';
import 'openai_service.dart';

/// Service that handles interview flow: questions, evaluation, and report generation.
/// Uses OpenAI when API key is configured, otherwise falls back to built-in questions and mock feedback.
class InterviewService {
  static final InterviewService _instance = InterviewService._internal();
  factory InterviewService() => _instance;
  InterviewService._internal();

  OpenAIService? _openAI;
  OpenAIService? get _api {
    if (!ApiConfig.hasOpenAiKey) return null;
    _openAI ??= OpenAIService(apiKey: ApiConfig.openAiApiKey);
    return _openAI;
  }

  static const List<String> _domains = [
    'Software Engineering',
    'Product Management',
    'Data Science',
    'Machine Learning',
    'Frontend Development',
    'Backend Development',
    'Full Stack',
    'DevOps',
    'System Design',
    'Behavioral',
  ];

  static final Map<String, List<String>> _domainQuestions = {
    'Software Engineering': [
      'Tell me about yourself and why you are interested in this position.',
      'Describe a challenging project you worked on and how you overcame obstacles.',
      'How do you approach code reviews and maintain code quality?',
      'Explain your experience with version control and collaborative development.',
      'What design patterns do you use most often and why?',
      'How do you handle conflicting requirements from stakeholders?',
      'Describe your testing strategy for a new feature.',
      'What is your approach to debugging complex issues?',
    ],
    'Product Management': [
      'Tell me about yourself and your experience in product management.',
      'How do you prioritize features when building a product roadmap?',
      'Describe a product you launched from idea to launch.',
      'How do you gather and incorporate user feedback?',
      'What metrics do you track to measure product success?',
      'How do you handle competing stakeholder priorities?',
      'Describe a time when you had to make a tough product decision.',
      'How do you stay informed about market and user needs?',
    ],
    'Data Science': [
      'Tell me about yourself and your data science background.',
      'Describe a machine learning project you worked on end-to-end.',
      'How do you handle imbalanced datasets?',
      'Explain your approach to feature engineering.',
      'What validation techniques do you use for models?',
      'How do you communicate technical results to non-technical stakeholders?',
      'Describe your experience with A/B testing.',
      'What tools and frameworks do you use for data analysis?',
    ],
    'Machine Learning': [
      'Tell me about yourself and your ML experience.',
      'Explain the difference between supervised and unsupervised learning.',
      'Describe how you would approach a classification problem.',
      'What is overfitting and how do you prevent it?',
      'Explain a neural network architecture you have worked with.',
      'How do you evaluate model performance?',
      'Describe your experience with NLP or computer vision.',
      'What ethical considerations do you have when deploying ML models?',
    ],
    'Frontend Development': [
      'Tell me about yourself and your frontend development experience.',
      'How do you ensure cross-browser compatibility?',
      'Describe your approach to building responsive UIs.',
      'What is your experience with state management?',
      'How do you optimize frontend performance?',
      'Explain your testing strategy for UI components.',
      'Describe your experience with accessibility (a11y).',
      'What frontend frameworks or libraries do you prefer and why?',
    ],
    'Backend Development': [
      'Tell me about yourself and your backend experience.',
      'Describe your experience designing RESTful or GraphQL APIs.',
      'How do you handle database migrations?',
      'Explain your approach to caching and scaling.',
      'How do you ensure API security?',
      'Describe your experience with message queues or event-driven systems.',
      'What is your approach to monitoring and observability?',
      'How do you structure and organize backend code?',
    ],
    'Full Stack': [
      'Tell me about yourself and your full stack development experience.',
      'How do you coordinate between frontend and backend teams?',
      'Describe your preferred full stack architecture.',
      'How do you handle authentication and authorization?',
      'What is your approach to API design?',
      'Describe your deployment and DevOps experience.',
      'How do you ensure consistency between client and server?',
      'What trade-offs do you consider when choosing technologies?',
    ],
    'DevOps': [
      'Tell me about yourself and your DevOps experience.',
      'Describe your CI/CD pipeline setup.',
      'How do you manage infrastructure as code?',
      'What is your approach to containerization and orchestration?',
      'How do you handle secrets and configuration management?',
      'Describe your monitoring and alerting strategy.',
      'How do you ensure high availability?',
      'What is your experience with cloud platforms?',
    ],
    'System Design': [
      'Tell me about yourself and your system design experience.',
      'How would you design a URL shortening service?',
      'Describe how you would design a chat application.',
      'How would you design a scalable video streaming platform?',
      'Explain your approach to designing a distributed cache.',
      'How would you design a rate limiter?',
      'Describe how you would design a search autocomplete system.',
      'How would you design a notification system?',
    ],
    'Behavioral': [
      'Tell me about yourself and why you are interested in this role.',
      'Describe a time when you had to work with a difficult team member.',
      'Give an example of when you failed and what you learned.',
      'Describe a situation where you had to meet a tight deadline.',
      'Tell me about a time you demonstrated leadership.',
      'How do you handle feedback and criticism?',
      'Describe a project where you had to learn something new quickly.',
      'Tell me about a time you had to make a decision with incomplete information.',
    ],
  };

  List<String> get domains => List.unmodifiable(_domains);

  bool get useOpenAI => _api != null;

  /// Starts an interview session. Uses OpenAI to generate questions when API key is set.
  Future<InterviewSession> startInterview(InterviewConfig config) async {
    List<String> questions;
    if (_api != null) {
      try {
        questions = await _api!.generateQuestions(
          domain: config.domain,
          count: config.numQuestions,
          resumeContext: config.resumeText,
        );
      } catch (e) {
        questions = _getQuestionsForDomain(config.domain, config.numQuestions);
      }
    } else {
      questions = _getQuestionsForDomain(config.domain, config.numQuestions);
    }
    return InterviewSession(
      sessionId: DateTime.now().millisecondsSinceEpoch.toString(),
      config: config,
      questions: questions,
      startedAt: DateTime.now(),
    );
  }

  List<String> _getQuestionsForDomain(String domain, int count) {
    final base = _domainQuestions[domain] ?? _domainQuestions['Behavioral']!;
    final result = <String>[];
    for (var i = 0; i < count && i < base.length; i++) {
      result.add(base[i]);
    }
    while (result.length < count && base.isNotEmpty) {
      result.add(base[result.length % base.length]);
    }
    return result;
  }

  /// Submits an answer. Uses OpenAI when available; otherwise returns mock feedback.
  Future<InterviewFeedback> submitAnswer({
    required String question,
    required String answer,
    String? resumeContext,
  }) async {
    if (_api != null) {
      try {
        final eval = await _api!.evaluateAnswer(question: question, answer: answer);
        return eval.feedback;
      } catch (_) {}
    }
    return _generateMockFeedback(question, answer);
  }

  /// Evaluates answer and returns feedback + suggested improvement (for report).
  Future<AnswerEvaluation> evaluateAnswerWithSuggestion({
    required String question,
    required String answer,
  }) async {
    if (_api != null) {
      try {
        return await _api!.evaluateAnswer(question: question, answer: answer);
      } catch (_) {}
    }
    final feedback = _generateMockFeedback(question, answer);
    return AnswerEvaluation(
      feedback: feedback,
      suggestedImprovement: answer,
    );
  }

  InterviewFeedback _generateMockFeedback(String question, String answer) {
    final length = answer.length;
    final fluency = (60.0 + (length.clamp(50, 500) / 10)).clamp(50.0, 95.0);
    final content = (65.0 + (length.clamp(30, 400) / 8)).clamp(55.0, 92.0);
    final confidence = (70.0 + (length.clamp(40, 350) / 12)).clamp(60.0, 90.0);
    final fillerWords = (answer.toLowerCase().split(RegExp(r'\s+')).where(
          (w) => ['um', 'uh', 'like', 'you know'].contains(w),
        )).length;

    return InterviewFeedback(
      fluency: fluency,
      content: content,
      confidence: confidence,
      fillerWords: fillerWords,
      overallFeedback: _getOverallFeedback(fluency, content, confidence),
      suggestions: _getSuggestions(fluency, content, confidence, fillerWords),
      timestamp: DateTime.now(),
    );
  }

  String _getOverallFeedback(double f, double c, double conf) {
    final avg = (f + c + conf) / 3;
    if (avg >= 85) {
      return 'Excellent answer! You demonstrated strong communication skills and relevant experience. Your response was clear and well-structured.';
    }
    if (avg >= 70) {
      return 'Good answer! You covered the key points. Consider adding more specific examples to strengthen your response.';
    }
    return 'Your answer could be improved. Try to provide more concrete examples and structure your response with a clear beginning, middle, and end.';
  }

  List<String> _getSuggestions(double f, double c, double conf, int fillers) {
    final list = <String>[];
    if (f < 75) list.add('Work on speaking more fluently and reducing pauses');
    if (c < 75) list.add('Include more specific examples from your experience');
    if (conf < 75) list.add('Speak with more confidence and conviction');
    if (fillers > 2) list.add('Reduce filler words like "um" and "uh"');
    if (list.isEmpty) list.add('Keep up the great work!');
    return list;
  }

  /// Generates the full interview performance report.
  Future<InterviewReport> generateReport({
    required String candidateName,
    required List<Map<String, String>> qaPairs,
    required List<AnswerEvaluation> evaluations,
    int wordsPerMinute = 81,
  }) async {
    if (_api != null) {
      try {
        return await _api!.generateReport(
          candidateName: candidateName,
          qaPairs: qaPairs,
          evaluations: evaluations,
          wordsPerMinute: wordsPerMinute,
        );
      } catch (_) {}
    }
    return _generateMockReport(candidateName, qaPairs, evaluations, wordsPerMinute);
  }

  InterviewReport _generateMockReport(
    String candidateName,
    List<Map<String, String>> qaPairs,
    List<AnswerEvaluation> evaluations,
    int wordsPerMinute,
  ) {
    final avg = evaluations.isEmpty
        ? 72.0
        : evaluations.map((e) => e.feedback.averageScore).reduce((a, b) => a + b) / evaluations.length;
    final fillerTotal = evaluations.fold<int>(0, (s, e) => s + e.feedback.fillerWords);
    return InterviewReport(
      candidateName: candidateName,
      overallScore: avg.round(),
      communicationScore: (avg * 0.9).round().clamp(0, 100),
      technicalScore: (avg * 1.1).round().clamp(0, 100),
      problemSolvingScore: (avg * 0.95).round().clamp(0, 100),
      behavioralScore: (avg * 0.85).round().clamp(0, 100),
      wordsPerMinute: wordsPerMinute,
      fillerWords: fillerTotal,
      speechRecommendation: 'You spoke at $wordsPerMinute words/min. ${fillerTotal > 5 ? "Work on taking silent pauses instead of using filler words." : "Good pacing. Keep it up!"}',
      executiveSummary: '$candidateName demonstrates potential. Based on ${qaPairs.length} questions, focus on articulating thoughts clearly and reducing filler words.',
      keyStrengths: [
        'Strong technical foundation',
        'Good project experience',
        'Familiarity with relevant technologies',
        'Enthusiasm for the field',
      ],
      areasForImprovement: [
        'Speech pace and clarity',
        'Filler word usage',
        'Verbal communication confidence',
        'Articulating complex ideas',
      ],
      detailedQa: qaPairs.asMap().entries.map((e) {
        final idx = e.key;
        final qa = e.value;
        final eval = idx < evaluations.length ? evaluations[idx] : null;
        return QaAnalysis(
          questionNumber: idx + 1,
          question: qa['question'] ?? '',
          userResponse: qa['answer'] ?? '',
          suggestedImprovement: eval?.suggestedImprovement ?? qa['answer'] ?? '',
        );
      }).toList(),
    );
  }
}
