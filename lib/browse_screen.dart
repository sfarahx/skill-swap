import 'package:flutter/material.dart';

import 'imports.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  List<AppUser> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // read everyone except me from the database
  Future<void> loadUsers() async {
    List<AppUser> result = await DatabaseHelper().getOtherUsers(currentUser.id);

    if (!mounted) return;

    setState(() {
      users = result;
      loading = false;
    });
  }

  // one card for one person
  Widget userCard(BuildContext context, AppUser user) {
    List<String> learn = currentUser.learnableFrom(user);
    List<String> teach = currentUser.teachableTo(user);

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              PersonAvatar(user: user, size: 48),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: fsTitle,
                        fontWeight: FontWeight.bold,
                        color: mainText,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      user.headline,
                      style: const TextStyle(fontSize: fsMedium, color: mutedText),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            'You can learn',
            style: TextStyle(fontSize: fsSmall, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 6),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: learn.map((s) => SkillChip(s, offered: true)).toList(),
          ),

          const SizedBox(height: 12),

          const Text(
            'You can teach',
            style: TextStyle(fontSize: fsSmall, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 6),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: teach.map((s) => SkillChip(s, offered: false)).toList(),
          ),

          const SizedBox(height: 16),

          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserProfileScreen(user: user),
                ),
              );
            },
            child: const Text('View Profile'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // the screen width decides: 1 card per row (phone) or 2 (tablet / web)
    double screenWidth = MediaQuery.of(context).size.width;
    double contentWidth = screenWidth > 1000 ? 1000 : screenWidth;
    bool isWide = screenWidth >= 700;
    double cardWidth = isWide ? (contentWidth - 32 - 12) / 2 : contentWidth - 32;

    List<Widget> cards = [];
    for (AppUser user in users) {
      // a swap needs a skill in both directions: skip people I can't learn
      // from, or who have nothing to learn from me
      if (currentUser.learnableFrom(user).isEmpty ||
          currentUser.teachableTo(user).isEmpty) {
        continue;
      }

      cards.add(SizedBox(width: cardWidth, child: userCard(context, user)));
    }

    return SingleChildScrollView(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Find people to exchange skills with.',
                  style: TextStyle(fontSize: fsBody, color: mutedText),
                ),

                const SizedBox(height: 14),

                if (loading)
                  const Center(child: CircularProgressIndicator())
                else if (cards.isEmpty)
                  const Text(
                    'No matches yet. Add the skills you offer and want in your profile to find people to swap with.',
                    style: TextStyle(fontSize: fsBody, color: mutedText),
                  )
                else
                  Wrap(spacing: 12, runSpacing: 12, children: cards),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
