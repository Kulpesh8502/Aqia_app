import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass_card.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _nameController = TextEditingController();
  final _institutionController = TextEditingController();
  bool _isEditing = false;
  bool _isDarkMode = true;
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    super.dispose();
  }
  
  Future<void> _loadUserData() async {
    final user = _authService.getCurrentUserModel();
    if (user != null) {
      final userData = await _firestoreService.getUser(user.uid);
      if (userData != null) {
        setState(() {
          _nameController.text = userData.name ?? '';
          _institutionController.text = userData.institution ?? '';
        });
      } else {
        setState(() {
          _nameController.text = user.name ?? '';
        });
      }
    }
  }
  
  Future<void> _saveProfile() async {
    final user = _authService.getCurrentUserModel();
    if (user == null) return;
    
    await _firestoreService.updateUser(user.uid, {
      'name': _nameController.text.trim(),
      'institution': _institutionController.text.trim(),
    });
    
    setState(() => _isEditing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );
  }
  
  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    
    if (confirm == true) {
      await _authService.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final user = _authService.getCurrentUserModel();
    
    return Scaffold(
      backgroundColor: AppTheme.blackBackground,
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save'),
            )
          else
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() => _isEditing = true);
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Profile Picture
            Stack(
              children: [
                CircleAvatar(
                  radius: 60,
                  backgroundColor: AppTheme.primaryBlue,
                  backgroundImage: user?.profileImageUrl != null
                      ? NetworkImage(user!.profileImageUrl!)
                      : null,
                  child: user?.profileImageUrl == null
                      ? Text(
                          user?.name?.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(
                            fontSize: 48,
                            color: AppTheme.whiteText,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : null,
                ),
                if (_isEditing)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: AppTheme.whiteText,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Name
            GlassCard(
              padding: EdgeInsets.zero,
              child: TextField(
                controller: _nameController,
                enabled: _isEditing,
                style: const TextStyle(color: AppTheme.whiteText),
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person, color: AppTheme.whiteText),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Email (Read-only)
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.email, color: AppTheme.whiteText),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.whiteText,
                          ),
                        ),
                        Text(
                          user?.email ?? '',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.whiteText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Institution
            GlassCard(
              padding: EdgeInsets.zero,
              child: TextField(
                controller: _institutionController,
                enabled: _isEditing,
                style: const TextStyle(color: AppTheme.whiteText),
                decoration: const InputDecoration(
                  labelText: 'Institution',
                  prefixIcon: Icon(Icons.school, color: AppTheme.whiteText),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Settings Section
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.whiteText,
              ),
            ),
            const SizedBox(height: 16),
            
            // Dark Mode Toggle
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dark_mode, color: AppTheme.whiteText),
                      SizedBox(width: 16),
                      Text(
                        'Dark Mode',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.whiteText,
                        ),
                      ),
                    ],
                  ),
                  Switch(
                    value: _isDarkMode,
                    onChanged: (value) {
                      setState(() => _isDarkMode = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            
            // Edit Resume
            GlassCard(
              padding: const EdgeInsets.all(16),
              onTap: () {
                // Navigate to resume editor
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resume editor coming soon')),
                );
              },
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.description, color: AppTheme.whiteText),
                      SizedBox(width: 16),
                      Text(
                        'Edit Resume',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.whiteText,
                        ),
                      ),
                    ],
                  ),
                  Icon(Icons.chevron_right, color: AppTheme.whiteText),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Logout Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _handleLogout,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: AppTheme.whiteText.withValues(alpha: 0.6)),
                ),
                child: Text(
                  'Logout',
                  style: TextStyle(color: AppTheme.whiteText.withValues(alpha: 0.9)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

