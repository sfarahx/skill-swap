import 'package:flutter/material.dart';

import 'imports.dart';

// Centers the content and stops it from getting too wide on big screens
class ResponsiveBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveBody({super.key, required this.child, this.maxWidth = 560});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,

      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),

        child: child,
      ),
    );
  }
}

// A label above a TextField
class FieldLabel extends StatelessWidget {
  final String label;
  final String hint;
  final int maxLines;
  final bool obscure;
  final TextEditingController? controller;
  final TextInputType? keyboardType;

  const FieldLabel(
    this.label,
    this.hint, {
    super.key,
    this.maxLines = 1,
    this.obscure = false,
    this.controller,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: fsMedium,
              fontWeight: FontWeight.w600,
              color: mutedText,
            ),
          ),

          const SizedBox(height: 6),

          TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            maxLines: obscure ? 1 : maxLines,
            style: const TextStyle(fontSize: fsBody),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(fontSize: fsBody, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

// White Card with a thin border (most boxes in the app use this)
class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,

      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: cardBorder),
        ),

        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// offered = true -> green chip, offered = false -> blue chip
class SkillChip extends StatelessWidget {
  final String label;
  final bool offered;

  const SkillChip(this.label, {super.key, required this.offered});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: fsMedium, color: mainText)),
      backgroundColor: offered ? offeredColor : wantedColor,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      visualDensity: VisualDensity.compact,
    );
  }
}

// Circle with the person's initials
class PersonAvatar extends StatelessWidget {
  final AppUser user;
  final double size;

  const PersonAvatar({super.key, required this.user, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: user.avatarColor,

      child: Text(
        user.initials,
        style: TextStyle(
          fontSize: size * 0.36,
          color: avatarText,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Small colored label: Pending (yellow) or Accepted (green)
class StatusPill extends StatelessWidget {
  final String status;
  final bool uppercase;

  const StatusPill({super.key, required this.status, this.uppercase = false});

  @override
  Widget build(BuildContext context) {
    bool accepted = status == 'Accepted';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: accepted ? acceptedColor : pendingColor,
        borderRadius: BorderRadius.circular(16),
      ),

      child: Text(
        uppercase ? status.toUpperCase() : status,
        style: TextStyle(
          fontSize: fsSmall,
          fontWeight: FontWeight.w600,
          color: accepted ? const Color(0xFF166534) : const Color(0xFF92400E),
        ),
      ),
    );
  }
}

// Card with a title and a group of chips, e.g. "Skills I Offer"
class SkillGroupCard extends StatelessWidget {
  final String title;
  final List<String> skills;
  final bool offered;

  const SkillGroupCard({
    super.key,
    required this.title,
    required this.skills,
    required this.offered,
  });

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: fsTitle,
              fontWeight: FontWeight.bold,
              color: mainText,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map((s) => SkillChip(s, offered: offered)).toList(),
          ),
        ],
      ),
    );
  }
}

// "You'll learn" / "You'll teach" card (highlighted = the tinted learn card)
class SwapSummaryCard extends StatelessWidget {
  final String title;
  final String direction;
  final String skill;
  final String subtitle;
  final bool highlighted;

  const SwapSummaryCard({
    super.key,
    required this.title,
    required this.direction,
    required this.skill,
    required this.subtitle,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: fsTitle,
                fontWeight: FontWeight.w600,
                color: highlighted ? primary : mainText,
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

        const SizedBox(height: 16),

        Text(
          skill,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: highlighted ? primary : mainText,
          ),
        ),

        const SizedBox(height: 6),

        Text(subtitle, style: const TextStyle(fontSize: fsSmall, color: mutedText)),
      ],
    );

    if (highlighted) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlight,
          borderRadius: BorderRadius.circular(8),
        ),
        child: content,
      );
    }

    return SurfaceCard(padding: const EdgeInsets.all(16), child: content);
  }
}
