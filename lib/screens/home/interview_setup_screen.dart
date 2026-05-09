import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../widgets/starry_background.dart';
import '../../models/interview_session.dart';
import '../../services/interview_service.dart';
import 'interview_screen.dart';

/// Shown after tapping Start Interview. Lets user select domain, number of questions, and resume.
class InterviewSetupScreen extends StatefulWidget {
  final String? initialResumePath;

  const InterviewSetupScreen({super.key, this.initialResumePath});

  @override
  State<InterviewSetupScreen> createState() => _InterviewSetupScreenState();
}

class _InterviewSetupScreenState extends State<InterviewSetupScreen> {
  String? _selectedDomain;
  int _numQuestions = 8;
  late String? _resumePath;
  final _resumeContextController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _resumePath = widget.initialResumePath;
  }

  @override
  void dispose() {
    _resumeContextController.dispose();
    super.dispose();
  }

  bool _isStarting = false;

  final _interviewService = InterviewService();
  final _domains = InterviewService().domains;

  Future<void> _pickResume() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      final file = result.files.single;
      setState(() {
        _resumePath = file.path ?? (file.name.isNotEmpty ? file.name : null);
      });
      // On web, path can be null - we still have the file selected
      if (_resumePath == null && file.name.isNotEmpty) {
        setState(() => _resumePath = file.name);
      }
    }
  }

  Future<void> _startInterview() async {
    final domain = _selectedDomain;
    if (domain == null || domain.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an interview domain'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isStarting = true);

    try {
      final session = await _interviewService.startInterview(
        InterviewConfig(
          domain: domain,
          numQuestions: _numQuestions,
          resumePath: _resumePath,
          resumeText: _resumeContextController.text.trim().isEmpty
              ? null
              : _resumeContextController.text.trim(),
        ),
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InterviewScreen(session: session),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start interview: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.blackBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Interview Setup',
          style: TextStyle(
            color: AppTheme.whiteText,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: StarryBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              const Text(
                'Configure your interview',
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.lightGrayText,
                ),
              ),
              const SizedBox(height: 24),
              _buildDomainDropdown(),
              const SizedBox(height: 20),
              _buildNumQuestionsField(),
              const SizedBox(height: 20),
              _buildResumeUpload(),
              const SizedBox(height: 16),
              _buildResumeContextField(),
              const SizedBox(height: 32),
              _buildStartButton(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDomainDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.track_changes, size: 20, color: AppTheme.lightGrayText),
            const SizedBox(width: 8),
            const Text(
              'Select Interview Domain:',
              style: TextStyle(
                color: AppTheme.whiteText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.carbonGrayDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.glassBorder),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedDomain,
              isExpanded: true,
              hint: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text('-- Choose Domain --', style: TextStyle(color: AppTheme.grayText)),
              ),
              dropdownColor: AppTheme.carbonGrayDark,
              icon: const Padding(
                padding: EdgeInsets.only(right: 12),
                child: Icon(Icons.keyboard_arrow_down, color: AppTheme.whiteText),
              ),
              items: _domains
                  .map((d) => DropdownMenuItem(
                        value: d,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Text(d, style: const TextStyle(color: AppTheme.whiteText)),
                        ),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedDomain = v),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumQuestionsField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.format_list_numbered, size: 20, color: AppTheme.lightGrayText),
            const SizedBox(width: 8),
            const Text(
              'Number of Questions:',
              style: TextStyle(
                color: AppTheme.whiteText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 100,
          child: TextFormField(
            initialValue: _numQuestions.toString(),
            keyboardType: TextInputType.number,
            style: const TextStyle(color: AppTheme.whiteText, fontSize: 16),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppTheme.carbonGrayDark,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.glassBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppTheme.glassBorder),
              ),
            ),
            onChanged: (v) {
              final n = int.tryParse(v);
              if (n != null && n >= 1 && n <= 20) setState(() => _numQuestions = n);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildResumeUpload() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.description_outlined, size: 20, color: AppTheme.lightGrayText),
            const SizedBox(width: 8),
            const Text(
              'Upload Resume (PDF only):',
              style: TextStyle(
                color: AppTheme.whiteText,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: AppTheme.carbonGrayDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.glassBorder),
          ),
          child: Row(
            children: [
              Material(
                color: AppTheme.carbonGrayLight,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: _pickResume,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Text('Choose File', style: TextStyle(color: AppTheme.whiteText, fontWeight: FontWeight.w500)),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  _resumePath != null ? _resumePath!.split(RegExp(r'[/\\]')).last : 'No file chosen',
                  style: TextStyle(
                    color: _resumePath != null ? AppTheme.lightGrayText : AppTheme.grayText,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildResumeContextField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Paste resume summary (optional - helps AI tailor questions)',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.lightGrayText,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.carbonGrayDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.glassBorder),
          ),
          child: TextField(
            controller: _resumeContextController,
            maxLines: 4,
            style: const TextStyle(color: AppTheme.whiteText, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Paste key experience, skills, education...',
              hintStyle: TextStyle(color: AppTheme.grayText, fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: AppTheme.buttonGradientDecoration(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isStarting ? null : _startInterview,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: _isStarting
                  ? const Center(
                      child: SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.rocket_launch, size: 24, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          'START INTERVIEW',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }
}
