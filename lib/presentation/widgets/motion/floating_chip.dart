import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'motion_tokens.dart';

class FloatingChip extends StatelessWidget {
  const FloatingChip({
    required this.index,
    required this.active,
    required this.child,
    super.key,
  });

  final int index;
  final ValueNotifier<int?> active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) active.value = index;
      },
      onExit: (_) {
        if (active.value == index) active.value = null;
      },
      child: ValueListenableBuilder<int?>(
        valueListenable: active,
        child: child,
        builder: (context, hovered, child) {
          final distance = hovered == null ? 2 : (hovered - index).abs();
          return AnimatedScale(
            scale: switch (distance) {
              0 => 1.06,
              1 => 1.025,
              _ => 1,
            },
            duration: MotionTokens.hover,
            curve: MotionTokens.spring,
            child: child,
          );
        },
      ),
    );
  }
}
