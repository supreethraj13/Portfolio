import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'section_reveal.dart';

class HeroCollage extends StatelessWidget {
  const HeroCollage({required this.desktop, super.key});

  final bool desktop;

  Widget _phone(int index, double width) {
    const screens = [
      ('goalchart', 'GoalChart app splash screen'),
      ('favplaces', 'favPlaces app showing saved places in Bengaluru'),
      ('attentionpay', 'AttentionPay app showing payment URL verification'),
    ];
    const delays = [1280, 1160, 1400];
    final (asset, label) = screens[index];
    const surface = PortfolioPalette.light;
    return RevealStep(
      delay: Duration(milliseconds: delays[index]),
      duration: const Duration(milliseconds: 700),
      distance: 24,
      initialOpacity: .72,
      child: SizedBox(
        width: width,
        child: AspectRatio(
          aspectRatio: 9 / 19,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(color: surface.border, width: .5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                'assets/images/hero/$asset.png',
                fit: BoxFit.cover,
                semanticLabel: label,
                errorBuilder: (_, _, _) => ColoredBox(color: surface.surface),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => RevealStep(
    delay: const Duration(milliseconds: 160),
    distance: 24,
    initialOpacity: .75,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: PortfolioPalette.light.surface,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const inset = 12.0;
            const gap = 16.0;
            final width = constraints.maxWidth;
            if (desktop) {
              final scale = math.min(1.0, (width - 2 * inset - 2 * gap) / 580);
              return Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned(
                    top: inset,
                    left: inset,
                    right: inset,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: gap,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 48),
                          child: _phone(0, 180 * scale),
                        ),
                        _phone(1, 220 * scale),
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: _phone(2, 180 * scale),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            final side = math.min(180.0, width * .35);
            final middle = math.min(220.0, width * .45);
            final group = math.min(
              width - 2 * inset,
              side * 2 + middle + 2 * gap,
            );
            final edge = (width - group) / 2;
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned(left: edge, top: inset + 48, child: _phone(0, side)),
                Positioned(
                  right: edge,
                  top: inset + 32,
                  child: _phone(2, side),
                ),
                Positioned(
                  left: (width - middle) / 2,
                  top: inset,
                  child: _phone(1, middle),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
