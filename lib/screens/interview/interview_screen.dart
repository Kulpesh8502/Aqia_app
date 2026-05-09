import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/waveform_animation.dart';
import '../../widgets/feedback_card.dart';
import '../../services/auth_service.dart';
import '../../services/speech_service.dart';
import '../../services/api_service.dart';
import '../../services/firestore_service.dart';
import '../../models/interview_feedback.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});
  
  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final _speechService = SpeechService();
  final _authService = AuthService();
  final _apiService = ApiService();
  final _firestoreService = FirestoreService();
  final _textController = TextEditingController();
  
  String _currentQuestion = 'Loading question...';
  String _userAnswer = '';
  InterviewFeedback? _feedback;
  bool _isListening = false;
  bool _isLoading = false;
  bool _showFeedback = false;
  int _questionNumber = 1;
  
  @override
  void initState() {
    super.initState();
    _loadQuestion();
    _speechService.initialize();
  }
  
  @override
  void dispose() {
    _textController.dispose();
    _speechService.dispose();
    super.dispose();
  }
  
  Future<void> _loadQuestion() async {
    setState(() => _isLoading = true);
    try {
      final user = _authService.getCurrentUserModel();
      final question = await _apiService.getQuestion(
        user?.uid ?? '',
        'general',
      );
      setState(() {
        _currentQuestion = question;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _currentQuestion = 'Tell me about yourself.';
        _isLoading = false;
      });
    }
  }
  
  Future<void> _startListening() async {
    setState(() => _isListening = true);
    _textController.clear();
    
    await _speechService.startListening(
      onResult: (result) {
        setState(() {
          _userAnswer = result;
          _textController.text = result;
        });
      },
      onError: () {
        setState(() => _isListening = false);
      },
    );
  }
  
  Future<void> _stopListening() async {
    await _speechService.stopListening();
    setState(() => _isListening = false);
  }
  
  Future<void> _submitAnswer() async {
    if (_userAnswer.isEmpty && _textController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide an answer')),
      );
      return;
    }
    
    final answer = _userAnswer.isEmpty ? _textController.text : _userAnswer;
    
    setState(() {
      _isLoading = true;
      _showFeedback = false;
    });
    
    try {
      final user = _authService.getCurrentUserModel();
      final feedback = await _apiService.getFeedback(
        user?.uid ?? '',
        _currentQuestion,
        answer,
      );
      
      // Save to Firestore
      if (user != null) {
        await _firestoreService.saveFeedback(user.uid, feedback);
      }
      
      setState(() {
        _feedback = feedback;
        _showFeedback = true;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }
  
  Future<void> _nextQuestion() async {
    setState(() {
      _questionNumber++;
      _userAnswer = '';
      _textController.clear();
      _feedback = null;
      _showFeedback = false;
    });
    await _loadQuestion();
  }
  
  Future<void> _endSession() async {
    Navigator.pop(context);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blackBackground,
      appBar: AppBar(
        title: Text('Question $_questionNumber'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Card
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Question:',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _currentQuestion,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppTheme.whiteText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Answer Section
            if (!_showFeedback) ...[
              // Input Method Toggle
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isListening ? _stopListening : _startListening,
                      icon: Icon(_isListening ? Icons.stop : Icons.mic),
                      label: Text(_isListening ? 'Stop Recording' : 'Voice Input'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isListening
                            ? AppTheme.bluePrimary
                            : AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Text input is always available via text field
                      },
                      icon: const Icon(Icons.keyboard),
                      label: const Text('Text Input'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Waveform Animation
              if (_isListening) ...[
                const WaveformAnimation(
                  isActive: true,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(height: 16),
              ],
              
              // Text Input Field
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
                  onChanged: (value) {
                    setState(() => _userAnswer = value);
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Submit Answer'),
                ),
              ),
            ],
            
            // Feedback Section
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
              
              // Feedback Cards
              Row(
                children: [
                  Expanded(
                    child: FeedbackCard(
                      title: 'Fluency',
                      value: _feedback!.fluency,
                      icon: Icons.speed,
                      color: AppTheme.highlightGray,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FeedbackCard(
                      title: 'Content',
                      value: _feedback!.content,
                      icon: Icons.description,
                      color: AppTheme.grayText,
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
                      color: AppTheme.bluePrimary,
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
              
              // Overall Feedback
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
                      ..._feedback!.suggestions.map((suggestion) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: AppTheme.primaryBlue,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                suggestion,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.whiteText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _endSession,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppTheme.whiteText),
                      ),
                      child: const Text('End Session'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nextQuestion,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Next Question'),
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
}

