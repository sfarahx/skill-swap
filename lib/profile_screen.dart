import 'package:flutter/material.dart';

import 'imports.dart';

// The logged-in user's own profile (Profile tab)
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int receivedCount = 0;
  int sentCount = 0;

  @override
  void initState() {
    super.initState();
    loadSwapCounts();
  }

  Future<void> loadSwapCounts() async {
    int received = await countRecieved(currentUser.id);
    int sent = await countSent(currentUser.id);
    if (!mounted) return;
    setState(() {
      receivedCount = received;
      sentCount = sent;
    });
  }

  Future<void> editProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    );

    // back from Edit Profile: refresh so the saved changes show up
    await loadSwapCounts();
  }

  Future<int> countRecieved(int userId) async {
    List<Swap> swaps = await DatabaseHelper().getSwapsFor(userId);
    return swaps
        .where((swap) => swap.received && swap.status != 'Declined')
        .length;
  }

  Future<int> countSent(int userId) async {
    List<Swap> swaps = await DatabaseHelper().getSwapsFor(userId);
    return swaps
        .where((swap) => !swap.received && swap.status != 'Declined')
        .length;
  }

  @override
  Widget build(BuildContext context) {
    String bioText = currentUser.bio.isEmpty
        ? 'Tell others a little about yourself.'
        : currentUser.bio;

    return ResponsiveBody(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    PersonAvatar(user: currentUser, size: 96),

                    const SizedBox(height: 12),

                    Text(
                      currentUser.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: mainText,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      bioText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: fsBody, color: mutedText),
                    ),

                    const SizedBox(height: 22),

                    SkillGroupCard(
                      title: 'Skills I Offer',
                      skills: currentUser.offered,
                      offered: true,
                    ),

                    const SizedBox(height: 12),

                    SkillGroupCard(
                      title: 'Skills I Want',
                      skills: currentUser.wanted,
                      offered: false,
                    ),
                  ],
                ),
              ),
            ),



            const SizedBox(height: 12),

            Text(
              'Swaps received: $receivedCount',
              style: const TextStyle(
                fontSize: fsBody,
                fontWeight: FontWeight.bold,
                color: mutedText,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              'Swaps sent: $sentCount',
              style: const TextStyle(
                fontSize: fsBody,
                fontWeight: FontWeight.bold,
                color: mutedText,
              ),
            ),
            
            const SizedBox(height: 12),


            ElevatedButton(
              onPressed: editProfile,
              child: const Text('Edit Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
