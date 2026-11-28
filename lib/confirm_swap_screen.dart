import 'package:flutter/material.dart';

import 'imports.dart';

// Step 2 of a swap request: review and send
class ConfirmSwapScreen extends StatelessWidget {
  final AppUser user;
  final String learn;
  final String teach;

  const ConfirmSwapScreen({
    super.key,
    required this.user,
    required this.learn,
    required this.teach,
  });

  Future<void> sendRequest(BuildContext context) async {
    // save the request in the database, so it appears in My Swaps > Sent
    await DatabaseHelper().addSwap(
      requesterId: currentUser.id,
      receiverId: user.id,
      learn: learn,
      teach: teach,
    );

    if (!context.mounted) return;

    // open the main screen on the My Swaps tab (index 1) and clear the request screens
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const MainShell(initialIndex: 1)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Swap Request')),

      body: ResponsiveBody(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          PersonAvatar(user: user, size: 38),

                          const SizedBox(width: 10),

                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: fsBody,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      SwapSummaryCard(
                        title: 'You’ll learn',
                        direction: '${user.firstName} → You',
                        skill: learn,
                        subtitle: 'Skill offered by ${user.firstName}',
                        highlighted: true,
                      ),

                      const SizedBox(height: 14),

                      SwapSummaryCard(
                        title: 'You’ll teach',
                        direction: 'You → ${user.firstName}',
                        skill: teach,
                        subtitle: 'Skill offered by you',
                      ),

                      const SizedBox(height: 16),

                      Text(
                        '${user.firstName} will receive your request and can accept or decline it.',
                        style: const TextStyle(fontSize: fsBody, color: mutedText),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              ElevatedButton(
                onPressed: () {
                  sendRequest(context);
                },
                child: const Text('Send Swap Request'),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  'Go Back',
                  style: TextStyle(
                    fontSize: fsBody,
                    color: primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
