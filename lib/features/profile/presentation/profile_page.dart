import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker/core/theme/theme_provider.dart';
import 'package:expense_tracker/core/theme/neumorphic.dart';
import 'package:expense_tracker/services/firebase_service.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // User info section
          NeumorphicCard(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(height: 16),
                Text(
                  FirebaseService.instance.currentUser?.email ?? 'User',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Settings section
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: NeumorphicTheme.textColor,
            ),
          ),
          const SizedBox(height: 16),

          // Theme toggle
          NeumorphicCard(
            child: SwitchListTile(
              title: Text(
                'Dark Mode',
                style: TextStyle(color: NeumorphicTheme.textColor),
              ),
              value: themeProvider.isDark,
              onChanged: (value) => themeProvider.toggleTheme(),
              activeColor: NeumorphicTheme.accentColor,
              inactiveTrackColor: NeumorphicTheme.textColor.withOpacity(0.3),
              inactiveThumbColor: NeumorphicTheme.baseColor,
            ),
          ),
          const SizedBox(height: 16),

          // Sign out button
          NeumorphicButton(
            onPressed: () {
              FirebaseService.instance.signOut();
            },
            child: Text(
              'Sign Out',
              style: TextStyle(
                color: NeumorphicTheme.accentColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
