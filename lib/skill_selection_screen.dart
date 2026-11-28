import 'package:flutter/material.dart';

import 'imports.dart';

// Step 1 of a swap request: choose one skill to learn and one to teach
class SkillSelectionScreen extends StatefulWidget {
  final AppUser user;

  const SkillSelectionScreen({super.key, required this.user});

  @override
  State<SkillSelectionScreen> createState() => _SkillSelectionScreenState();
}

class _SkillSelectionScreenState extends State<SkillSelectionScreen> {
  List<String> learnOptions = [];
  List<String> teachOptions = [];
  String? learn;
  String? teach;

  @override
  void initState() {
    super.initState();
    learnOptions = currentUser.learnableFrom(widget.user);
    teachOptions = currentUser.teachableTo(widget.user);

    // start with the first option of each list selected
    if (learnOptions.isNotEmpty) learn = learnOptions[0];
    if (teachOptions.isNotEmpty) teach = teachOptions[0];
  }

  // one selectable row (looks like a radio button, like in the wireframe)
  Widget optionRow(String option, String? selected, Function(String) onChanged) {
    bool isSelected = selected == option;

    return InkWell(
      onTap: () => onChanged(option),

      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? highlight : Colors.white,
          border: Border.all(
            color: isSelected ? primary : borderGrey,
            width: isSelected ? 1.5 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),

        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: isSelected ? primary : Colors.grey,
            ),

            const SizedBox(width: 10),

            Text(
              option,
              style: TextStyle(
                fontSize: fsBody,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                color: isSelected ? primary : mainText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // the card with the title, the direction label and the options
  Widget choiceCard(
    String title,
    String direction,
    String subtitle,
    List<String> options,
    String? selected,
    Function(String) onChanged,
  ) {
    List<Widget> children = [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,

        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: fsTitle,
              fontWeight: FontWeight.bold,
              color: mainText,
            ),
          ),

          Text(
            direction,
            style: const TextStyle(
              fontSize: fsSmall,
              fontWeight: FontWeight.bold,
              color: mutedText,
            ),
          ),
        ],
      ),

      const SizedBox(height: 4),

      Text(subtitle, style: const TextStyle(fontSize: fsMedium, color: mutedText)),

      const SizedBox(height: 10),
    ];

    for (String option in options) {
      children.add(optionRow(option, selected, onChanged));
    }

    if (options.isEmpty) {
      children.add(
        const Text(
          'No matching skills.',
          style: TextStyle(fontSize: fsBody, color: mutedText),
        ),
      );
    }

    return SurfaceCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppUser user = widget.user;
    bool canContinue = learn != null && teach != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose Skills')),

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
                      const Text(
                        'Select what you want to learn and what you will teach.',
                        style: TextStyle(fontSize: fsBody, color: mutedText),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          PersonAvatar(user: user, size: 34),

                          const SizedBox(width: 10),

                          Text(
                            'Swapping with ${user.name}',
                            style: const TextStyle(
                              fontSize: fsBody,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      choiceCard(
                        'I’ll learn',
                        '${user.firstName} → You',
                        'Choose one skill ${user.firstName} offers that you want.',
                        learnOptions,
                        learn,
                        (value) {
                          setState(() {
                            learn = value;
                          });
                        },
                      ),

                      const SizedBox(height: 14),

                      choiceCard(
                        'I’ll teach',
                        'You → ${user.firstName}',
                        'Choose one skill you offer that ${user.firstName} wants.',
                        teachOptions,
                        teach,
                        (value) {
                          setState(() {
                            teach = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // onPressed: null disables the button until both skills are chosen
              ElevatedButton(
                onPressed: canContinue
                    ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ConfirmSwapScreen(
                              user: user,
                              learn: learn!,
                              teach: teach!,
                            ),
                          ),
                        );
                      }
                    : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
