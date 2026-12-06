import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

class SectionReveal extends StatefulWidget {
  const SectionReveal({
    required this.child,
    this.staggered = false,
    this.onLoad = false,
    this.duration = const Duration(seconds: 1),
    super.key,
  });

  final Widget child;
  final bool staggered;
  final bool onLoad;
  final Duration duration;

  @override
  State<SectionReveal> createState() => _SectionRevealState();
}

class _SectionRevealState extends State<SectionReveal>
    with SingleTickerProviderStateMixin {
  final _visibilityKey = UniqueKey();
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: 1,
  );
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    if (widget.onLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    if (_revealed || !mounted) return;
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
    final content = _RevealTimeline(
      controller: _controller,
      duration: widget.duration,
      child: widget.staggered ? widget.child : RevealStep(child: widget.child),
    );
    if (widget.onLoad) return content;
    return VisibilityDetector(
      key: _visibilityKey,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0) _reveal();
      },
      child: content,
    );
  }
}

class _RevealTimeline extends InheritedWidget {
  const _RevealTimeline({
    required this.controller,
    required this.duration,
    required super.child,
  });

  final Animation<double> controller;
  final Duration duration;

  @override
  bool updateShouldNotify(_RevealTimeline oldWidget) =>
      controller != oldWidget.controller || duration != oldWidget.duration;
}

class RevealStep extends StatelessWidget {
  const RevealStep({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(seconds: 1),
    this.distance = 12,
    this.initialOpacity = .94,
    super.key,
  });

  static const headingDelay = Duration(milliseconds: 80);
  static const contentDelay = Duration(milliseconds: 160);

  static Duration itemDelay(int index) =>
      contentDelay + Duration(milliseconds: (index * 48).clamp(0, 600));

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double distance;
  final double initialOpacity;

  @override
  Widget build(BuildContext context) {
    final timeline = context
        .dependOnInheritedWidgetOfExactType<_RevealTimeline>();
    if (timeline == null) return child;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: timeline.controller,
      child: child,
      builder: (context, child) {
        final elapsed =
            timeline.controller.value * timeline.duration.inMicroseconds;
        // Start at the final state until the first visibility event. During
        // the reveal, even the least opaque frame remains readable.
        final progress = reduceMotion || timeline.controller.value == 1
            ? 1.0
            : ((elapsed - delay.inMicroseconds) / duration.inMicroseconds)
                  .clamp(0.0, 1.0);
        final fade = Curves.easeOutCubic.transform(progress);
        final rise = Curves.easeOutQuart.transform(progress);
        return Transform.translate(
          offset: Offset(0, distance * (1 - rise)),
          child: Opacity(
            opacity: initialOpacity + (1 - initialOpacity) * fade,
            child: child,
          ),
        );
      },
    );
  }
}

/// Samples the enclosing section's controller without adding another ticker.
class TimelineMotion extends StatelessWidget {
  const TimelineMotion({
    required this.duration,
    required this.builder,
    this.delay = Duration.zero,
    this.child,
    super.key,
  });

  final Duration duration;
  final Duration delay;
  final Widget? child;
  final Widget Function(BuildContext, double, Widget?) builder;

  @override
  Widget build(BuildContext context) {
    final timeline = context
        .dependOnInheritedWidgetOfExactType<_RevealTimeline>();
    if (timeline == null || MediaQuery.disableAnimationsOf(context)) {
      return builder(context, 1, child);
    }
    return AnimatedBuilder(
      animation: timeline.controller,
      child: child,
      builder: (context, child) {
        final elapsed =
            timeline.controller.value * timeline.duration.inMicroseconds;
        final progress = timeline.controller.isCompleted
            ? 1.0
            : ((elapsed - delay.inMicroseconds) / duration.inMicroseconds)
                  .clamp(0.0, 1.0);
        return builder(context, progress, child);
      },
    );
  }
}
