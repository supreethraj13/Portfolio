import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class SectionReveal extends StatefulWidget {
  const SectionReveal({required this.child, super.key});

  final Widget child;

  @override
  State<SectionReveal> createState() => _SectionRevealState();
}

class _SectionRevealState extends State<SectionReveal>
    with SingleTickerProviderStateMixin {
  final _visibilityKey = UniqueKey();
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
    value: 1,
  );
  bool _revealed = false;

  void _reveal(VisibilityInfo info) {
    if (_revealed || !mounted || info.visibleFraction <= 0) return;
    _revealed = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && _controller.isAnimating) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    VisibilityDetectorController.instance.forget(_visibilityKey);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: _reveal,
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final progress = reduceMotion ? 1.0 : _controller.value;
          final opacity = Curves.easeOutCubic.transform(progress);
          final offset = Curves.easeOutQuart.transform(progress);
          // The resting and animated states are both readable if a frame stalls.
          return Transform.translate(
            offset: Offset(0, 12 * (1 - offset)),
            child: Opacity(opacity: .94 + .06 * opacity, child: child),
          );
        },
      ),
    );
  }
}
