import 'package:flutter/material.dart';

import 'imports.dart';

// Profile of another person (opened from Browse)
class UserProfileScreen extends StatelessWidget {
  final AppUser user;

  const UserProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile Detail')),

      body: ResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              // the content scrolls, the button stays at the bottom
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      PersonAvatar(user: user, size: 96),

                      const SizedBox(height: 14),

                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: mainText,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        user.bio,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: fsBody, color: mutedText),
                      ),

                      const SizedBox(height: 24),

                      SkillGroupCard(
                        title: 'Skills I Offer',
                        skills: user.offered,
                        offered: true,
                      ),

                      const SizedBox(height: 12),

                      SkillGroupCard(
                        title: 'Skills I Want',
                        skills: user.wanted,
                        offered: false,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SkillSelectionScreen(user: user),
                    ),
                  );
                },
                child: const Text('Request Swap'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
