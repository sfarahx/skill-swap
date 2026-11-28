import 'package:flutter/material.dart';

import 'imports.dart';

class MySwapsScreen extends StatefulWidget {
  const MySwapsScreen({super.key});

  @override
  State<MySwapsScreen> createState() => _MySwapsScreenState();
}

class _MySwapsScreenState extends State<MySwapsScreen> {
  bool showReceived = false;
  List<Swap> swaps = [];

  @override
  void initState() {
    super.initState();
    loadSwaps();
  }

  // read my swaps (sent and received) from the database
  Future<void> loadSwaps() async {
    List<Swap> result = await DatabaseHelper().getSwapsFor(currentUser.id);

    if (!mounted) return;

    setState(() {
      swaps = result;
    });
  }

  // the small "Sent" / "Received" switch
  Widget toggleButton(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? primary : chipGrey,
          borderRadius: BorderRadius.circular(18),
        ),

        child: Text(
          label,
          style: TextStyle(
            fontSize: fsBody,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }

  // one card for one swap request
  Widget swapCard(Swap swap) {
    String name = swap.otherUser.name;

    return InkWell(
      borderRadius: BorderRadius.circular(8),

      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SwapDetailScreen(swap: swap)),
        );

        // we are back from the details screen: reload, the status may have changed
        loadSwaps();
      },

      child: SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            StatusPill(status: swap.status, uppercase: true),

            const SizedBox(height: 10),

            Text(
              swap.received ? 'Received from $name' : 'Sent to $name',
              style: const TextStyle(
                fontSize: fsTitle,
                fontWeight: FontWeight.bold,
                color: mainText,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'I learn: ${swap.skillToLearn}',
              style: const TextStyle(fontSize: fsBody, color: mutedText),
            ),

            const SizedBox(height: 2),

            Text(
              'I teach: ${swap.skillToTeach}',
              style: const TextStyle(fontSize: fsBody, color: mutedText),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // keep only the swaps of the selected tab (declined ones are hidden)
    List<Swap> visibleSwaps = [];
    for (Swap swap in swaps) {
      if (swap.received == showReceived && swap.status != 'Declined') {
        visibleSwaps.add(swap);
      }
    }

    List<Widget> children = [
      Row(
        children: [
          toggleButton('Sent', !showReceived, () {
            setState(() {
              showReceived = false;
            });
          }),

          const SizedBox(width: 8),

          toggleButton('Received', showReceived, () {
            setState(() {
              showReceived = true;
            });
          }),
        ],
      ),

      const SizedBox(height: 18),

      Text(
        showReceived ? 'Received requests' : 'Sent requests',
        style: const TextStyle(
          fontSize: fsBody,
          fontWeight: FontWeight.bold,
          color: mutedText,
        ),
      ),

      const SizedBox(height: 4),

      Text(
        showReceived
            ? 'Requests sent to you. Open a request to view details.'
            : 'Requests you sent. Open a request to view details.',
        style: const TextStyle(fontSize: fsMedium, color: mutedText),
      ),

      const SizedBox(height: 14),
    ];

    if (visibleSwaps.isEmpty) {
      children.add(
        const Text(
          'No requests yet.',
          style: TextStyle(fontSize: fsBody, color: mutedText),
        ),
      );
    }

    for (Swap swap in visibleSwaps) {
      children.add(swapCard(swap));
      children.add(const SizedBox(height: 12));
    }

    return ResponsiveBody(
      child: ListView(padding: const EdgeInsets.all(16), children: children),
    );
  }
}
