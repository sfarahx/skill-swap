import 'package:flutter/material.dart';

import 'imports.dart';

// The side menu. onSelect gets the tab number: 0 = Browse, 1 = My Swaps, 2 = Profile
class AppDrawer extends StatelessWidget {
  final Function(int) onSelect;

  const AppDrawer({super.key, required this.onSelect});

  Widget menuItem(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: ListTile(
        tileColor: highlight,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(label, style: const TextStyle(fontSize: 15, color: mainText)),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,

      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: PersonAvatar(user: currentUser, size: 56),
              ),

              const SizedBox(height: 10),

              Text(
                currentUser.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: mainText,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                currentUser.email,
                style: const TextStyle(fontSize: fsMedium, color: mutedText),
              ),

              const SizedBox(height: 20),

              menuItem('Profile', () {
                Navigator.pop(context); // close the drawer
                onSelect(2);
              }),

              menuItem('Browse', () {
                Navigator.pop(context);
                onSelect(0);
              }),

              menuItem('My Swaps', () {
                Navigator.pop(context);
                onSelect(1);
              }),

              menuItem('Log out', () {
                // nobody is logged in any more
                currentUser = AppUser();

                // remove every screen and go back to Login
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
