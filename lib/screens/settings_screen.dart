// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Keep this for the User type

import '../providers/theme_provider.dart';
import '../services/auth_service.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context);
    // This now works because we added the getter in AuthService
    final User? user = authService.currentUser;

    // Helper to build list tiles consistently
    Widget buildListTile({
      required String title,
      required IconData icon,
      String? subtitle,
      Widget? trailing,
      VoidCallback? onTap,
    }) {
      return ListTile(
        leading: Icon(icon, color: Colors.grey.shade600),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing,
        onTap: onTap,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      ),
      body: ListView(
        children: [
          if (user != null)
            _buildUserInfoHeader(context, user),
          _buildSectionHeader('Account'),
          buildListTile(
            title: 'My Profile',
            icon: Icons.person_outline,
            onTap: () {
              if (user != null) {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (ctx) => ProfileScreen(userId: user.uid),
                ));
              }
            },
          ),
          const Divider(),
          _buildSectionHeader('App Settings'),
          buildListTile(
            title: 'Dark Mode',
            icon: Icons.dark_mode_outlined,
            trailing: Switch(
              value: themeProvider.isDarkMode,
              onChanged: (value) {
                themeProvider.toggleTheme(value);
              },
            ),
          ),
          buildListTile(
            title: 'Notifications',
            icon: Icons.notifications_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const NotificationsScreen()),
              );
            },
          ),
          const Divider(),
          const SizedBox(height: 20),
          buildListTile(
            title: 'Sign Out',
            icon: Icons.logout,
            // --- *** THIS IS THE FIX FOR THE WARNING *** ---
            onTap: () {
              // We removed 'async' and the unused variable, as they are not needed.
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Confirm Sign Out'),
                  content: const Text('Are you sure you want to sign out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        // AuthService handles the sign out.
                        authService.signOut();
                        // The AuthWrapper in main.dart will automatically handle navigation.
                        // We pop the dialog.
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Sign Out', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              // --- *** END OF FIX *** ---
            },
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets for a cleaner build method (NO CHANGES HERE) ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildUserInfoHeader(BuildContext context, User user) {
    String userInitial = user.displayName?.isNotEmpty == true
        ? user.displayName![0].toUpperCase()
        : 'U';

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: user.photoURL != null && user.photoURL!.isNotEmpty
                ? NetworkImage(user.photoURL!)
                : null,
            child: user.photoURL == null || user.photoURL!.isEmpty
                ? Text(userInitial, style: const TextStyle(fontSize: 24))
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName ?? 'Chirp User',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  overflow: TextOverflow.ellipsis,
                ),
                if (user.email != null)
                  Text(
                    user.email!,
                    style: TextStyle(color: Colors.grey.shade600),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
