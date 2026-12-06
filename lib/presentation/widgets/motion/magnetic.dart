import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'motion_tokens.dart';

class Magnetic extends StatefulWidget {
  const Magnetic({required this.child, super.key});

  final Widget child;

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  final _target = ValueNotifier(Offset.zero);

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return MouseRegion(
      onHover: (event) {
        if (event.kind != PointerDeviceKind.mouse) return;
        final box = context.findRenderObject() as RenderBox;
        final delta = event.localPosition - box.size.center(Offset.zero);
        if (delta.distance > 60) {
          _target.value = Offset.zero;
        } else {
          _target.value = delta * (MotionTokens.magneticDistance / 60);
        }
      },
      onExit: (_) => _target.value = Offset.zero,
      child: ValueListenableBuilder<Offset>(
        valueListenable: _target,
        child: widget.child,
        builder: (context, target, child) => TweenAnimationBuilder<Offset>(
          tween: Tween(end: target),
          duration: MotionTokens.hover,
          curve: MotionTokens.spring,
          child: child,
          builder: (context, offset, child) =>
              Transform.translate(offset: offset, child: child),
        ),
      ),
    );
  }
}
