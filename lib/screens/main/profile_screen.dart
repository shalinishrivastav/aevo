import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:aevo_app/providers/auth_provider.dart';
import 'package:aevo_app/services/user_profile_service.dart';
import 'package:aevo_app/screens/main/achievements_screen.dart';
import 'package:aevo_app/screens/main/edit_profile_screen.dart';
import 'package:aevo_app/screens/auth/signup_screen.dart';

/// Profile screen showing user information and settings
/// Allows users to view profile and sign out
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Profile header
              _buildProfileHeader(context),
              const SizedBox(height: 32),

              // Profile options
              _buildProfileOptions(context),
              const SizedBox(height: 32),

              // Sign out button
              _buildSignOutButton(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds profile header with avatar and info
  Widget _buildProfileHeader(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final userName = authProvider.displayName ?? 'User';
        final userEmail = authProvider.userEmail ?? 'No email';

        return FutureBuilder<Map<String, dynamic>?>(
          future: UserProfileService().fetchProfile(),
          builder: (context, snap) {
            final profile = snap.data;
            final bio = profile?['bio'] as String?;
            final phone = profile?['phone'] as String?;
            final avatarKey = profile?['avatar'] as String?; // emoji key

            return Column(
          children: [
            // Avatar
            GestureDetector(
              onTap: () => _showImagePicker(context),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(context).colorScheme.secondary,
                    ],
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    backgroundImage: authProvider.profileImageUrl != null
                        ? NetworkImage(authProvider.profileImageUrl!)
                        : null,
                    child: authProvider.profileImageUrl == null
                        ? (avatarKey != null
                            ? Text(
                                avatarKey,
                                style: const TextStyle(fontSize: 40),
                              )
                            : Icon(
                                Icons.person,
                                size: 50,
                                color: Theme.of(context).colorScheme.primary,
                              ))
                        : null,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Name
            Text(
              userName,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),

            // Email
            Text(
              userEmail,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
            ),

            if (bio != null && bio.isNotEmpty) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  bio,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],

            if (phone != null && phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              Chip(
                avatar: const Icon(Icons.phone, size: 16),
                label: Text(phone),
              ),
            ],

            // Role chip (fetched async when opening edit)
            const SizedBox(height: 16),
            const Chip(
              label: Text('Student'),
              avatar: Icon(Icons.school, size: 18),
            ),
          ],
            );
          },
        );
      },
    );
  }

  /// Builds profile options list
  Widget _buildProfileOptions(BuildContext context) {
    final options = [
      {
        'title': 'Edit Profile',
        'icon': Icons.edit_outlined,
        'onTap': () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            )
      },
      {'title': 'Settings', 'icon': Icons.settings_outlined, 'onTap': () {}},
      {
        'title': 'Achievements',
        'icon': Icons.emoji_events_outlined,
        'onTap': () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AchievementsScreen(),
              ),
            )
      },
      {'title': 'Help & Support', 'icon': Icons.help_outline, 'onTap': () {}},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: options.map((option) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(
                option['icon'] as IconData,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(option['title'] as String),
              trailing: const Icon(Icons.chevron_right),
              onTap: option['onTap'] as VoidCallback,
            ),
          );
        }).toList(),
      ),
    );
  }

  // Dialog-based editor replaced by full-screen editor

  Future<void> _showImagePicker(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement camera functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Camera feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement gallery functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Gallery feature coming soon!')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.remove_circle),
              title: const Text('Remove Photo'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement remove photo functionality
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Remove photo feature coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds sign out button
  Widget _buildSignOutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () async {
            final authProvider =
                Provider.of<AuthProvider>(context, listen: false);
            try {
              await authProvider.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SignupScreen()),
                (route) => false,
              );
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sign out failed: $e')),
              );
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign Out'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
    );
  }
}
