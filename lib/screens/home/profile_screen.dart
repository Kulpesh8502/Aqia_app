import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isDarkMode = true;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          const SizedBox(height: 8),
          // User Profile Section
          Container(
            padding: const EdgeInsets.all(24),
            decoration: AppTheme.glassDecoration(borderRadius: 20),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.purplePrimary,
                        AppTheme.purpleDark,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.purplePrimary.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 48,
                    backgroundColor: Colors.transparent,
                    child: Text(
                      'JD',
                      style: TextStyle(
                        fontSize: 36,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'John Doe',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.whiteText,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.alternate_email, size: 16, color: AppTheme.lightGrayText),
                    const SizedBox(width: 6),
                    Text(
                      'john.doe@xample.com',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.lightGrayText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          // Settings Section
          Row(
            children: [
              Icon(Icons.settings, size: 20, color: AppTheme.lightGrayText),
              const SizedBox(width: 8),
              const Text(
                'Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.whiteText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Dark Mode Toggle
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Dark Mode',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.whiteText,
                  ),
                ),
                Switch(
                  value: _isDarkMode,
                  onChanged: (value) => setState(() => _isDarkMode = value),
                  activeTrackColor: AppTheme.gradientBlue.withValues(alpha: 0.5),
                  activeThumbColor: AppTheme.gradientBlue,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Email row
          GlassCard(
            padding: const EdgeInsets.all(16),
            onTap: () {},
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'john.doe@example.com',
                  style: TextStyle(
                    fontSize: 16,
                    color: AppTheme.whiteText,
                  ),
                ),
                Icon(Icons.chevron_right, color: AppTheme.lightGrayText),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Edit Resume
          GlassCard(
            padding: const EdgeInsets.all(16),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Edit Resume')),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.description_outlined, color: AppTheme.whiteText, size: 22),
                    SizedBox(width: 12),
                    Text(
                      'Edit Resume',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.whiteText,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.chevron_right, color: AppTheme.lightGrayText),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Log out
          GlassCard(
            padding: const EdgeInsets.all(16),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  backgroundColor: AppTheme.carbonGrayDark,
                  title: const Text('Log out'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Logged out')),
                        );
                      },
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.power_settings_new, color: AppTheme.whiteText, size: 22),
                    SizedBox(width: 12),
                    Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.whiteText,
                      ),
                    ),
                  ],
                ),
                Icon(Icons.chevron_right, color: AppTheme.lightGrayText),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
