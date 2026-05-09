import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../models/progress_data.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});
  
  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  String _selectedMetric = 'Confidence';
  
  @override
  Widget build(BuildContext context) {
    final user = _authService.getCurrentUserModel();
    
    return Scaffold(
      backgroundColor: AppTheme.blackBackground,
      appBar: AppBar(
        title: const Text('Analytics & Growth'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Metric Selector
            Row(
              children: [
                _buildMetricButton('Confidence', 'Confidence'),
                const SizedBox(width: 12),
                _buildMetricButton('Accuracy', 'Accuracy'),
                const SizedBox(width: 12),
                _buildMetricButton('Fluency', 'Fluency'),
              ],
            ),
            const SizedBox(height: 24),
            
            // Overall Growth Chart
            const Text(
              'Overall Growth',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.whiteText,
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                height: 250,
                child: StreamBuilder<List<ProgressData>>(
                  stream: _firestoreService.getProgress(user?.uid ?? ''),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(
                        child: Text(
                          'No data available yet',
                          style: TextStyle(color: AppTheme.whiteText),
                        ),
                      );
                    }
                    
                    final data = snapshot.data!.reversed.toList();
                    return _buildLineChart(data);
                  },
                ),
              ),
            ),
            const SizedBox(height: 32),
            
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
            StreamBuilder(
              stream: _firestoreService.getFeedbacks(user?.uid ?? ''),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const GlassCard(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No sessions yet',
                        style: TextStyle(color: AppTheme.whiteText),
                      ),
                    ),
                  );
                }
                
                final feedbacks = snapshot.data!.take(5).toList();
                return Column(
                  children: feedbacks.map((feedback) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Session ${feedbacks.indexOf(feedback) + 1}',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.whiteText,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Score: ${feedback.averageScore.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppTheme.whiteText.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                _buildMiniBar(feedback.fluency, AppTheme.highlightGray),
                                const SizedBox(height: 4),
                                _buildMiniBar(feedback.content, AppTheme.grayText),
                                const SizedBox(height: 4),
                                _buildMiniBar(feedback.confidence, AppTheme.bluePrimary),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 32),
            
            // Skill Breakdown
            const Text(
              'Skill Breakdown',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.whiteText,
              ),
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<ProgressData>>(
              stream: _firestoreService.getProgress(user?.uid ?? ''),
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const GlassCard(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No data available',
                        style: TextStyle(color: AppTheme.whiteText),
                      ),
                    ),
                  );
                }
                
                final latest = snapshot.data!.first;
                return GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 200,
                    child: _buildPieChart(latest),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMetricButton(String label, String value) {
    final isSelected = _selectedMetric == value;
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() => _selectedMetric = value);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? AppTheme.primaryBlue : Colors.transparent,
          side: BorderSide(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.whiteText.withValues(alpha: 0.3),
          ),
        ),
        child: Text(label),
      ),
    );
  }
  
  Widget _buildLineChart(List<ProgressData> data) {
    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 20,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: AppTheme.whiteText.withValues(alpha: 0.1),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < data.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      '${value.toInt() + 1}',
                      style: TextStyle(
                        color: AppTheme.whiteText.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${value.toInt()}%',
                  style: TextStyle(
                    color: AppTheme.whiteText.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(
            color: AppTheme.whiteText.withValues(alpha: 0.2),
          ),
        ),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: 100,
        lineBarsData: [
          LineChartBarData(
            spots: data.asMap().entries.map((entry) {
              double value = 0;
              switch (_selectedMetric) {
                case 'Confidence':
                  value = entry.value.confidenceScore;
                  break;
                case 'Accuracy':
                  value = entry.value.accuracy;
                  break;
                case 'Fluency':
                  value = entry.value.fluency;
                  break;
              }
              return FlSpot(entry.key.toDouble(), value);
            }).toList(),
            isCurved: true,
            color: AppTheme.primaryBlue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMiniBar(double value, Color color) {
    return Container(
      width: 60,
      height: 4,
      decoration: BoxDecoration(
        color: AppTheme.whiteText.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(2),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: value / 100,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
  
  Widget _buildPieChart(ProgressData data) {
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            value: data.confidenceScore,
            color: AppTheme.primaryBlue,
            title: '${data.confidenceScore.toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          ),
          PieChartSectionData(
            value: data.accuracy,
            color: AppTheme.grayText,
            title: '${data.accuracy.toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          ),
          PieChartSectionData(
            value: data.fluency,
            color: AppTheme.bluePrimary,
            title: '${data.fluency.toStringAsFixed(0)}%',
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppTheme.whiteText,
            ),
          ),
        ],
      ),
    );
  }
}

