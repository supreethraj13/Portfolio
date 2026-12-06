import 'package:flutter/material.dart';

import '../section_reveal.dart';
import 'motion_tokens.dart';

class SplitTextReveal extends StatelessWidget {
  const SplitTextReveal(
    this.text, {
    required this.style,
    this.letters = false,
    this.delay = Duration.zero,
    this.lastWordColor,
    this.endColor,
    this.distance = 12,
    super.key,
  });

  final String text;
  final TextStyle style;
  final bool letters;
  final Duration delay;
  final Color? lastWordColor;
  final Color? endColor;
  final double distance;

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    if (MediaQuery.disableAnimationsOf(context)) {
      if (lastWordColor == null) {
        return Text(text, style: style.copyWith(color: endColor));
      }
      final last = words.last;
      return Text.rich(
        TextSpan(
          text: text.substring(0, text.length - last.length),
          children: [
            TextSpan(
              text: last,
              style: TextStyle(color: lastWordColor),
            ),
          ],
        ),
        style: style,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: ' ',
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final space = painter.width;
        painter.dispose();
        var index = 0;
        return Wrap(
          spacing: space,
          children: [
            for (final (wordIndex, word) in words.indexed)
              if (word.isNotEmpty)
                Wrap(
                  children: [
                    for (final piece in letters ? word.characters : [word])
                      _piece(
                        piece,
                        delay +
                            (letters
                                    ? MotionTokens.letterGap
                                    : MotionTokens.wordGap) *
                                index++,
                        endColor ??
                            (wordIndex == words.length - 1
                                ? lastWordColor
                                : null),
                      ),
                  ],
                ),
          ],
        );
      },
    );
  }

  Widget _piece(String text, Duration start, Color? color) => TimelineMotion(
    delay: start,
    duration: MotionTokens.text + MotionTokens.tint,
    builder: (context, progress, _) {
      final slideMs = MotionTokens.text.inMilliseconds;
      final tintMs = MotionTokens.tint.inMilliseconds;
      final elapsedMs = progress * (slideMs + tintMs);
      final rise = (elapsedMs / slideMs).clamp(0.0, 1.0);
      final tint = ((elapsedMs - slideMs) / tintMs).clamp(0.0, 1.0);
      return ClipRect(
        child: Transform.translate(
          offset: Offset(
            0,
            distance * (1 - MotionTokens.spring.transform(rise)),
          ),
          child: Opacity(
            opacity: .72 + .28 * rise,
            child: Text(
              text,
              style: style.copyWith(
                color: color == null
                    ? null
                    : Color.lerp(style.color, color, tint),
              ),
            ),
          ),
        ),
      );
    },
  );
}
