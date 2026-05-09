import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          // Performance Score Section
          const Text(
            'Performance Score',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppTheme.whiteText,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 160,
                    height: 160,
                    child: CircularProgressIndicator(
                      value: 0.72,
                      strokeWidth: 12,
                      backgroundColor: AppTheme.carbonGray,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.gradientBlue,
                      ),
                    ),
                  ),
                  const Text(
                    '72',
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.whiteText,
                    ),
                  ),
                ],
              ),
            ),
          )
              .animate()
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1)),
          const SizedBox(height: 16),
          // Communication row
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Text(
                  'Communication 90',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.whiteText,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: 0.9,
                      minHeight: 8,
                      backgroundColor: AppTheme.carbonGray,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gradientBlue),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '9',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.whiteText.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ).animate(delay: 200.ms).fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),
          const SizedBox(height: 28),
          // Last 5 Sessions
          const Text(
            'Last 5 Sessions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(5, (index) {
            final scores = [60, 80, 70, 50, 65];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      'Session ${index + 1}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.whiteText,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: scores[index] / 100,
                          minHeight: 8,
                          backgroundColor: AppTheme.carbonGray,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.gradientBlue),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${scores[index]}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.whiteText,
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate(delay: (300 + index * 80).ms)
                .fadeIn(duration: 400.ms)
                .slideX(begin: index % 2 == 0 ? -0.1 : 0.1, end: 0);
          }),
          const SizedBox(height: 24),
          // Review Detailed Report Button
          SizedBox(
            width: double.infinity,
            child: Container(
              decoration: AppTheme.buttonGradientDecoration(),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.description, size: 22, color: Colors.white),
                        SizedBox(width: 12),
                        Text(
                          'Review Detailed Report',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ).animate(delay: 700.ms).fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0),
        ],
      ),
    );
  }
}
