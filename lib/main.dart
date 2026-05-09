import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/home/dashboard_screen.dart';

void main() {
  runApp(const AQIAApp());
}

class AQIAApp extends StatelessWidget {
  const AQIAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AQIA - AI Mock Interview Assistant',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const DashboardScreen(),
    );
  }
}
