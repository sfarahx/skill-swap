import 'package:flutter/material.dart';

import 'imports.dart';

// Holds the app bar, the drawer and the 3 bottom tabs
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int currentIndex = 0;

  final List<String> titles = ['Browse', 'My Swaps', 'Profile'];

  final List<Widget> pages = const [
    BrowseScreen(),
    MySwapsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // the hamburger icon appears automatically because of the drawer
      appBar: AppBar(title: Text(titles[currentIndex])),

      drawer: AppDrawer(
        onSelect: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),

      // show the page of the selected tab
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        selectedItemColor: primary,
        unselectedItemColor: mutedText,

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Browse',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.swap_horiz),
            label: 'My Swaps',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
