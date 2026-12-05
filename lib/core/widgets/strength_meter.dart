import 'package:flutter/material.dart';

import '../theme/neo_palette.dart';
import '../utils/password_generator.dart';

class StrengthMeter extends StatelessWidget {
  const StrengthMeter({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final strength = PasswordGenerator.analyze(password);
    final palette = NeoPalette.of(context);
    final activeSegments = ((strength.score + 1) * 4 / 5).ceil().clamp(1, 4);

    Color segmentColor(int index) {
      if (index >= activeSegments) return palette.muted;
      if (strength.score <= 1) return palette.pink;
      if (strength.score == 2) return palette.yellow;
      return index < 2 ? palette.teal : palette.mint;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: List<Widget>.generate(4, (index) {
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                height: 7,
                margin: EdgeInsets.only(right: index == 3 ? 0 : 6),
                decoration: BoxDecoration(
                  color: segmentColor(index),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: palette.border,
                    width: 1,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Text(
                strength.label,
                key: ValueKey<String>(strength.label),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${strength.entropyBits.toStringAsFixed(0)} bit',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: palette.textSecondary,
                fontFamily: 'JetBrainsMono',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
