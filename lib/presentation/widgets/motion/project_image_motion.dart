import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import '../../../core/theme/portfolio_tokens.dart';
import '../section_reveal.dart';
import 'motion_tokens.dart';

class ProjectImageMotion extends StatefulWidget {
  const ProjectImageMotion({required this.child, super.key});
  final Widget child;

  @override
  State<ProjectImageMotion> createState() => _ProjectImageMotionState();
}

class _ProjectImageMotionState extends State<ProjectImageMotion> {
  final _pointer = ValueNotifier<Offset?>(null);

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final palette = PortfolioPalette.of(context);
    return RepaintBoundary(
      child: MouseRegion(
        onHover: (event) {
          if (event.kind == PointerDeviceKind.mouse) {
            _pointer.value = event.localPosition;
          }
        },
        onExit: (_) => _pointer.value = null,
        child: LayoutBuilder(
          builder: (context, constraints) => ClipRect(
            child: Stack(
              children: [
                ValueListenableBuilder<Offset?>(
                  valueListenable: _pointer,
                  child: TimelineMotion(
                    delay: RevealStep.contentDelay,
                    duration: MotionTokens.glare,
                    child: widget.child,
                    builder: (context, progress, child) => ClipRect(
                      clipper: _Curtain(.2 + .8 * progress),
                      child: Transform.scale(
                        scale: 1.08 - .08 * progress,
                        child: child,
                      ),
                    ),
                  ),
                  builder: (context, position, child) =>
                      TweenAnimationBuilder<Offset>(
                        tween: Tween(
                          end: position == null
                              ? Offset.zero
                              : Offset(
                                  position.dx / constraints.maxWidth - .5,
                                  position.dy / (constraints.maxWidth * .75) -
                                      .5,
                                ),
                        ),
                        duration: MotionTokens.hover,
                        curve: Curves.easeOutCubic,
                        child: child,
                        builder: (context, tilt, child) => Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, .001)
                            ..rotateX(-tilt.dy * .105)
                            ..rotateY(tilt.dx * .105),
                          child: child,
                        ),
                      ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: ValueListenableBuilder<Offset?>(
                        valueListenable: _pointer,
                        builder: (context, position, _) {
                          if (position == null) return const SizedBox.shrink();
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Transform.translate(
                              offset: Offset(
                                (position.dx + 8).clamp(
                                  0.0,
                                  (constraints.maxWidth - 76).clamp(
                                    0.0,
                                    double.infinity,
                                  ),
                                ),
                                (position.dy + 8).clamp(
                                  0.0,
                                  (constraints.maxWidth * .75 - 44).clamp(
                                    0.0,
                                    double.infinity,
                                  ),
                                ),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: palette.ink,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    'View',
                                    style: TextStyle(color: palette.bg),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Curtain extends CustomClipper<Rect> {
  const _Curtain(this.revealed);
  final double revealed;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, size.height * (1 - revealed), size.width, size.height);

  @override
  bool shouldReclip(_Curtain oldClipper) => revealed != oldClipper.revealed;
}
