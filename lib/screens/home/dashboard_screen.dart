import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../widgets/starry_background.dart';
import '../../widgets/skill_progress_card.dart';
import 'interview_setup_screen.dart';
import 'analytics_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  String? _resumePath;

  Future<void> _pickResume() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _resumePath = result.files.single.path);
    }
  }

  void _navigateToInterviewSetup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InterviewSetupScreen(initialResumePath: _resumePath),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StarryBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: _selectedIndex == 0
                    ? _buildHomeContent()
                    : _selectedIndex == 1
                        ? const AnalyticsScreen()
                        : const ProfileScreen(),
              ),
              _buildBottomNav(),
            ],
          ),
        ),
      ),
    );
  }

  String get _appBarTitle {
    switch (_selectedIndex) {
      case 1:
        return 'Analytics & Growth';
      case 2:
        return 'Profile & Settings';
      default:
        return 'AQIA';
    }
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _appBarTitle,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              color: AppTheme.whiteText,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: AppTheme.whiteText, size: 26),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Welcome Section
          const Text(
            'Welcome Back!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.1, end: 0),
          const SizedBox(height: 8),
          Text(
            'Ready to ace your next interview?',
            style: TextStyle(
              fontSize: 16,
              color: AppTheme.lightGrayText,
            ),
          )
              .animate(delay: 100.ms)
              .fadeIn(duration: 400.ms)
              .slideY(begin: -0.05, end: 0),
          const SizedBox(height: 24),
          // Start Interview Button
          _buildStartInterviewButton(),
          const SizedBox(height: 28),
          // Your Progress
          const Text(
            'Your Progress',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          )
              .animate(delay: 200.ms)
              .fadeIn(duration: 400.ms)
              .slideX(begin: -0.1, end: 0),
          const SizedBox(height: 16),
          _buildProgressGrid(),
          const SizedBox(height: 24),
          // Upload Resume Button
          _buildUploadResumeButton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStartInterviewButton() {
    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: AppTheme.buttonGradientDecoration(),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _navigateToInterviewSetup,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rocket_launch, size: 24, color: Colors.white),
                  SizedBox(width: 12),
                  Text(
                    'Start Interview',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    )
        .animate(delay: 150.ms)
        .fadeIn(duration: 500.ms)
        .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
  }

  Widget _buildProgressGrid() {
    const skills = [
      ('Technical', 60, 80),
      ('Communication', 80, 100),
      ('Problem Solving', 70, 100),
      ('Behavioral', 50, 100),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.1,
      children: skills.asMap().entries.map((e) {
        final (title, score, max) = e.value;
        return SkillProgressCard(
          title: title,
          score: score,
          maxScore: max,
        ).animate(delay: (300 + e.key * 80).ms).fadeIn(duration: 400.ms).scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1, 1),
            );
      }).toList(),
    );
  }

  Widget _buildUploadResumeButton() {
    final hasFile = _resumePath != null;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _pickResume,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.gradientBlue.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.gradientBlue.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_upload, color: AppTheme.gradientBlue, size: 24),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    hasFile
                        ? _resumePath!.split(RegExp(r'[/\\]')).last
                        : 'Upload your latest resume',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.gradientBlue,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate(delay: 500.ms)
        .fadeIn(duration: 400.ms)
        .slideY(begin: 0.1, end: 0);
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.carbonGrayDark.withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: AppTheme.glassBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _navItem(Icons.home, 'Home', 0),
          _navItem(Icons.bar_chart, 'Analytics', 1),
          _navItem(Icons.person, 'Profile', 2),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 26,
            color: isSelected ? AppTheme.purplePrimary : AppTheme.grayText,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? AppTheme.purplePrimary : AppTheme.grayText,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
