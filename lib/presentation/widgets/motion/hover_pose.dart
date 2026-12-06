import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'motion_tokens.dart';

class HoverPose extends StatefulWidget {
  const HoverPose({
    required this.child,
    this.scale = 1,
    this.angle = 0,
    super.key,
  });
  final Widget child;
  final double scale;
  final double angle;

  @override
  State<HoverPose> createState() => _HoverPoseState();
}

class _HoverPoseState extends State<HoverPose> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) {
          setState(() => _hover = true);
        }
      },
      onExit: (_) {
        if (_hover) setState(() => _hover = false);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _hover ? 1 : 0),
        duration: MotionTokens.hover,
        curve: MotionTokens.spring,
        child: widget.child,
        builder: (context, value, child) => Transform.rotate(
          angle: widget.angle * value,
          child: Transform.scale(
            scale: 1 + (widget.scale - 1) * value,
            child: child,
          ),
        ),
      ),
    );
  }
}
