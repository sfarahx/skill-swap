import 'package:flutter/material.dart';

import 'imports.dart';

// One screen for the 3 wireframe versions:
// pending + received (Accept / Decline), pending + sent (waiting), accepted (contact info)
class SwapDetailScreen extends StatefulWidget {
  final Swap swap;

  const SwapDetailScreen({super.key, required this.swap});

  @override
  State<SwapDetailScreen> createState() => _SwapDetailScreenState();
}

class _SwapDetailScreenState extends State<SwapDetailScreen> {
  Future<void> accept() async {
    // save the new status in the database
    await DatabaseHelper().updateSwapStatus(widget.swap.id, 'Accepted');

    if (!mounted) return;

    setState(() {
      widget.swap.status = 'Accepted';
    });
  }

  Future<void> decline() async {
    await DatabaseHelper().updateSwapStatus(widget.swap.id, 'Declined');

    if (!mounted) return;

    widget.swap.status = 'Declined';
    Navigator.pop(context);
  }

  Widget infoText(String title, String body) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: mainText,
          ),
        ),

        const SizedBox(height: 6),

        Text(body, style: const TextStyle(fontSize: fsBody, color: mutedText)),
      ],
    );
  }

  // the text under the two cards depends on the status and on who sent the request
  Widget bottomMessage() {
    Swap swap = widget.swap;
    AppUser other = swap.otherUser;

    if (swap.status == 'Accepted') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Contact Information',
            style: TextStyle(
              fontSize: fsTitle,
              fontWeight: FontWeight.bold,
              color: mainText,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Email: ${other.email}',
            style: const TextStyle(fontSize: fsBody, color: mutedText),
          ),

          const SizedBox(height: 4),

          Text(
            'Phone: ${other.phone}',
            style: const TextStyle(fontSize: fsBody, color: mutedText),
          ),
        ],
      );
    }

    if (swap.received) {
      return infoText('Awaiting your response', 'Accept or decline to respond.');
    }

    return infoText(
      'Waiting for ${other.firstName} to respond',
      'You sent this swap request to ${other.firstName}. ${other.firstName} can accept or decline it.',
    );
  }

  @override
  Widget build(BuildContext context) {
    Swap swap = widget.swap;
    AppUser other = swap.otherUser;

    // Accept / Decline only for a pending request that was sent to me
    bool canRespond = swap.status == 'Pending' && swap.received;

    List<Widget> bottomButtons = [];
    if (canRespond) {
      bottomButtons.add(const SizedBox(height: 12));

      bottomButtons.add(
        ElevatedButton(onPressed: accept, child: const Text('Accept')),
      );

      bottomButtons.add(const SizedBox(height: 8));

      bottomButtons.add(
        OutlinedButton(onPressed: decline, child: const Text('Decline')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Swap Details')),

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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Text(
                            swap.received ? 'Received request' : 'Sent request',
                            style: const TextStyle(
                              fontSize: fsBody,
                              fontWeight: FontWeight.w600,
                              color: mutedText,
                            ),
                          ),

                          StatusPill(status: swap.status),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          PersonAvatar(user: other, size: 38),

                          const SizedBox(width: 10),

                          Text(
                            other.name,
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
                        direction: '${other.firstName} → You',
                        skill: swap.skillToLearn,
                        subtitle: 'Skill offered by ${other.firstName}',
                        highlighted: true,
                      ),

                      const SizedBox(height: 14),

                      SwapSummaryCard(
                        title: 'You’ll teach',
                        direction: 'You → ${other.firstName}',
                        skill: swap.skillToTeach,
                        subtitle: 'Skill offered by you',
                      ),

                      const SizedBox(height: 18),

                      bottomMessage(),
                    ],
                  ),
                ),
              ),

              Column(children: bottomButtons),
            ],
          ),
        ),
      ),
    );
  }
}
