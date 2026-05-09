import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../models/interview_session.dart';
import '../../models/interview_feedback.dart';
import '../../services/interview_service.dart';
import '../../services/openai_service.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/waveform_animation.dart';
import '../../widgets/feedback_card.dart';
import 'interview_report_screen.dart';

class InterviewScreen extends StatefulWidget {
  final InterviewSession session;

  const InterviewScreen({super.key, required this.session});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final _textController = TextEditingController();
  final _interviewService = InterviewService();

  late List<String> _questions;
  int _questionIndex = 0;
  String _userAnswer = '';
  bool _isListening = false;
  bool _useTextInput = true;
  bool _isLoading = false;
  bool _showFeedback = false;
  AnswerEvaluation? _evaluation;
  final List<Map<String, String>> _qaPairs = [];
  final List<AnswerEvaluation> _evaluations = [];

  InterviewFeedback? get _feedback => _evaluation?.feedback;

  String get _currentQuestion => _questions[_questionIndex];
  int get _questionNumber => _questionIndex + 1;
  bool get _hasNextQuestion => _questionIndex < _questions.length - 1;

  @override
  void initState() {
    super.initState();
    _questions = List.from(widget.session.questions);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _startListening() {
    setState(() {
      _isListening = true;
      _textController.clear();
    });
    // Simulate listening - in production, integrate speech_to_text
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isListening = false;
          _userAnswer = 'I am a software developer with experience in this domain...';
          _textController.text = _userAnswer;
        });
      }
    });
  }

  void _stopListening() {
    setState(() => _isListening = false);
  }

  Future<void> _submitAnswer() async {
    final answer = _userAnswer.isEmpty ? _textController.text.trim() : _userAnswer;
    if (answer.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide an answer')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _showFeedback = false;
    });

    try {
      final eval = await _interviewService.evaluateAnswerWithSuggestion(
        question: _currentQuestion,
        answer: answer,
      );
      if (mounted) {
        setState(() {
          _evaluation = eval;
          _qaPairs.add({'question': _currentQuestion, 'answer': answer});
          _evaluations.add(eval);
          _showFeedback = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error getting feedback: $e')),
        );
      }
    }
  }

  void _nextQuestion() {
    setState(() {
      _questionIndex++;
      _userAnswer = '';
      _textController.clear();
      _evaluation = null;
      _showFeedback = false;
    });
  }

  Future<void> _finishAndShowReport() async {
    setState(() => _isLoading = true);
    try {
      final report = await _interviewService.generateReport(
        candidateName: 'Candidate',
        qaPairs: _qaPairs,
        evaluations: _evaluations,
        wordsPerMinute: 81,
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InterviewReportScreen(report: report),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error generating report: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blackBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('AQIA'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Question $_questionNumber',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppTheme.whiteText,
              ),
            )
                .animate()
                .fadeIn(duration: 400.ms)
                .slideX(begin: -0.1, end: 0),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.gradientBlue, width: 1.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Retention $_questionNumber',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.gradientBlue,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Text(
                _currentQuestion,
                style: const TextStyle(
                  fontSize: 17,
                  color: AppTheme.whiteText,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 24),
            if (!_showFeedback) ...[
              Row(
                children: [
                  Expanded(
                    child: _inputToggle(
                      label: 'Text Input',
                      icon: Icons.keyboard,
                      isActive: _useTextInput,
                      onTap: () => setState(() {
                        _useTextInput = true;
                        _stopListening();
                      }),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _inputToggle(
                      label: 'Voice Input',
                      icon: Icons.mic,
                      isActive: !_useTextInput,
                      onTap: () => setState(() {
                        _useTextInput = false;
                        _startListening();
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_isListening) ...[
                const WaveformAnimation(isActive: true, color: AppTheme.purplePrimary),
                const SizedBox(height: 16),
              ],
              GlassCard(
                padding: EdgeInsets.zero,
                child: TextField(
                  controller: _textController,
                  maxLines: 6,
                  style: const TextStyle(color: AppTheme.whiteText),
                  decoration: InputDecoration(
                    hintText: 'Type or speak your answer here...',
                    hintStyle: TextStyle(
                      color: AppTheme.whiteText.withValues(alpha: 0.5),
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  onChanged: (v) => setState(() => _userAnswer = v),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: Container(
                  decoration: AppTheme.buttonGradientDecoration(),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isLoading ? null : _submitAnswer,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: _isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Submit Answer',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (_showFeedback && _feedback != null) ...[
              const Text(
                'Your Feedback',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.whiteText,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: FeedbackCard(
                      title: 'Fluency',
                      value: _feedback!.fluency,
                      icon: Icons.speed,
                      color: AppTheme.purplePrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FeedbackCard(
                      title: 'Content',
                      value: _feedback!.content,
                      icon: Icons.description,
                      color: AppTheme.gradientBlue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FeedbackCard(
                      title: 'Confidence',
                      value: _feedback!.confidence,
                      icon: Icons.trending_up,
                      color: AppTheme.bluePink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FeedbackCard(
                      title: 'Filler Words',
                      value: _feedback!.fillerWords.toDouble(),
                      icon: Icons.chat_bubble_outline,
                      color: AppTheme.blueAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              GlassCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Overall Feedback',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.whiteText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _feedback!.overallFeedback,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.whiteText,
                      ),
                    ),
                    if (_evaluation != null && _evaluation!.suggestedImprovement.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Suggested Improvement',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.whiteText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade900.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade700.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          _evaluation!.suggestedImprovement,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.whiteText,
                          ),
                        ),
                      ),
                    ],
                    if (_feedback!.suggestions.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Suggestions:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.whiteText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._feedback!.suggestions.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: AppTheme.purplePrimary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppTheme.whiteText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(
                          color: AppTheme.purplePrimary.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                        foregroundColor: AppTheme.lightGrayText,
                      ),
                      child: const Text('End Session'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      decoration: AppTheme.buttonGradientDecoration(),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _hasNextQuestion
                              ? _nextQuestion
                              : (_isLoading ? null : _finishAndShowReport),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: _hasNextQuestion
                                ? const Text(
                                    'Next Question',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : (_isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Finish',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      )),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _inputToggle({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.purplePrimary.withValues(alpha: 0.3)
                : AppTheme.carbonGrayDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? AppTheme.purplePrimary : AppTheme.glassBorder,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isActive ? AppTheme.purplePrimary : AppTheme.grayText,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? AppTheme.whiteText : AppTheme.grayText,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
