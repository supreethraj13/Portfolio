import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'phone_frame.dart';

class HeroCollage extends StatefulWidget {
  const HeroCollage({required this.desktop, super.key});

  final bool desktop;

  @override
  State<HeroCollage> createState() => _HeroCollageState();
}

class _HeroCollageState extends State<HeroCollage>
    with TickerProviderStateMixin {
  static const _entranceTime = Duration(milliseconds: 1340);
  final _visibilityKey = UniqueKey();
  late final _entrance = AnimationController(
    vsync: this,
    duration: _entranceTime,
    value: 1,
  )..addStatusListener((_) => _syncIdle());
  late final _idle = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  late final _motion = Listenable.merge([_entrance, _idle]);
  bool _visible = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_reduced) _entrance.forward(from: 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced && _entrance.isAnimating) _entrance.value = 1;
    _syncIdle();
  }

  void _syncIdle() {
    if (!_reduced && _visible && _entrance.isCompleted) {
      if (!_idle.isAnimating) _idle.repeat();
    } else if (_idle.isAnimating) {
      _idle.stop();
    }
  }

  @override
  void dispose() {
    VisibilityDetectorController.instance.forget(_visibilityKey);
    _entrance.dispose();
    _idle.dispose();
    super.dispose();
  }

  Widget _phone(int index, double width) {
    const screens = [
      ('goalchart', 'GoalChart app splash screen'),
      ('favplaces', 'favPlaces app showing saved places in Bengaluru'),
      ('attentionpay', 'AttentionPay app showing payment URL verification'),
    ];
    const delays = [420, 300, 540];
    final (asset, label) = screens[index];

    return AnimatedBuilder(
      animation: _motion,
      child: _HoverPhone(
        child: PhoneFrame(
          width: width,
          label: label,
          child: Image.asset(
            'assets/images/hero/$asset.png',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) =>
                ColoredBox(color: PortfolioPalette.light.surface),
          ),
        ),
      ),
      builder: (context, child) {
        if (_reduced) return child!;
        final elapsed = _entrance.value * _entranceTime.inMilliseconds;
        final progress = Curves.easeOutCubic.transform(
          ((elapsed - delays[index]) / 800).clamp(0.0, 1.0),
        );
        // Fade in from a visible state so an interrupted entrance never hides a phone.
        final float = _entrance.isCompleted
            ? 4 * math.sin(2 * math.pi * (_idle.value + index / 3))
            : 0.0;
        return Transform.translate(
          offset: Offset(0, 40 * (1 - progress) + float),
          child: Opacity(opacity: .65 + .35 * progress, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => VisibilityDetector(
    key: _visibilityKey,
    onVisibilityChanged: (info) {
      _visible = info.visibleFraction > 0;
      _syncIdle();
    },
    child: AnimatedBuilder(
      animation: _entrance,
      builder: (context, child) => Opacity(
        opacity: _reduced
            ? 1
            : .75 + .25 * (_entrance.value * 4).clamp(0.0, 1.0),
        child: child,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: PortfolioPalette.light.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final available = constraints.maxWidth;
            final gap = widget.desktop
                ? 20.0
                : (available * .028).clamp(6.0, 20.0);
            final scale = math.min(1.0, math.max(0, available - 2 * gap) / 610);
            final side = 190 * scale;
            final middle = 230 * scale;

            // Fit all three frames, their buttons and the hover scale inside the panel.
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: gap,
              children: [_phone(0, side), _phone(1, middle), _phone(2, side)],
            );
          },
        ),
      ),
    ),
  );
}

class _HoverPhone extends StatefulWidget {
  const _HoverPhone({required this.child});

  final Widget child;

  @override
  State<_HoverPhone> createState() => _HoverPhoneState();
}

class _HoverPhoneState extends State<_HoverPhone> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (_hovered) setState(() => _hovered = false);
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: !reduced && _hovered ? 1 : 0),
        duration: reduced ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        child: widget.child,
        builder: (context, value, child) {
          final progress = reduced ? 0.0 : value;
          return Transform.translate(
            offset: Offset(0, -8 * progress),
            child: Transform.scale(scale: 1 + .02 * progress, child: child),
          );
        },
      ),
    );
  }
}
