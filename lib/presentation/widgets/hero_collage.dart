import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'motion/motion_tokens.dart';
import 'phone_frame.dart';

class HeroCollage extends StatefulWidget {
  const HeroCollage({required this.desktop, super.key});

  final bool desktop;

  @override
  State<HeroCollage> createState() => _HeroCollageState();
}

class _HeroCollageState extends State<HeroCollage>
    with TickerProviderStateMixin {
  static final _entranceTime =
      MotionTokens.phoneLead +
      MotionTokens.phoneGap * 2 +
      MotionTokens.phoneRise +
      MotionTokens.screenWake +
      MotionTokens.glare;
  final _visibilityKey = UniqueKey();
  late final _entrance = AnimationController(
    vsync: this,
    duration: _entranceTime,
    value: 1,
  )..addStatusListener((_) => _syncIdle());
  late final _idle = AnimationController(
    vsync: this,
    duration: MotionTokens.idle,
  );
  late final _motion = Listenable.merge([_entrance, _idle]);
  final _pointer = ValueNotifier(Offset.zero);
  Offset _tilt = Offset.zero;

  void _smoothTilt() {
    _tilt = Offset.lerp(_tilt, _pointer.value, .1)!;
  }

  bool _visible = false;
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _idle.addListener(_smoothTilt);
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
    _pointer.dispose();
    super.dispose();
  }

  Widget _phone(int index, double width) {
    const screens = [
      ('goalchart', 'GoalChart app splash screen'),
      ('favplaces', 'favPlaces app showing saved places in Bengaluru'),
      ('attentionpay', 'AttentionPay app showing payment URL verification'),
    ];
    final delay =
        MotionTokens.phoneLead + MotionTokens.phoneGap * [1, 0, 2][index];
    final (asset, label) = screens[index];

    return AnimatedBuilder(
      animation: _motion,
      child: _HoverPhone(
        child: PhoneFrame(
          width: width,
          label: label,
          child: _PhoneScreen(
            entrance: _entrance,
            wakeAt: delay + MotionTokens.phoneRise,
            asset: Image.asset(
              'assets/images/hero/$asset.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              gaplessPlayback: true,
              errorBuilder: (_, _, _) =>
                  ColoredBox(color: PortfolioPalette.light.surface),
            ),
          ),
        ),
      ),
      builder: (context, child) {
        if (_reduced) return child!;
        final elapsed = _entrance.value * _entranceTime.inMilliseconds;
        final progress = MotionTokens.spring.transform(
          ((elapsed - delay.inMilliseconds) /
                  MotionTokens.phoneRise.inMilliseconds)
              .clamp(0.0, 1.0),
        );
        final depth = index == 1 ? .45 : 1.0;
        final float = _entrance.isCompleted
            ? MotionTokens.phoneFloat *
                  math.sin(2 * math.pi * (_idle.value + index / 3))
            : 0.0;
        final y = MotionTokens.phoneRiseDistance * (1 - progress) + float;
        final tilt = widget.desktop ? _tilt : Offset.zero;
        // Keep idle motion to a single composited transform per frame.
        final face = _entrance.isCompleted
            ? child!
            : Opacity(
                opacity: .65 + .35 * progress.clamp(0.0, 1.0),
                child: child,
              );
        if (tilt.distanceSquared < .0001) {
          return Transform.translate(offset: Offset(0, y), child: face);
        }
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.translationValues(0, y, 0)
            ..setEntry(3, 2, .001)
            ..rotateX(-tilt.dy * depth * 7 * math.pi / 180)
            ..rotateY(tilt.dx * depth * 7 * math.pi / 180),
          child: face,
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
    child: MouseRegion(
      onHover: (event) {
        if (!widget.desktop ||
            _reduced ||
            event.kind != PointerDeviceKind.mouse) {
          return;
        }
        final size = (context.findRenderObject() as RenderBox).size;
        _pointer.value = Offset(
          (2 * event.localPosition.dx / size.width - 1).clamp(-1.0, 1.0),
          (2 * event.localPosition.dy / size.height - 1).clamp(-1.0, 1.0),
        );
      },
      onExit: (_) => _pointer.value = Offset.zero,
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
              final scale = math.min(
                1.0,
                math.max(0, available - 2 * gap) / 610,
              );
              final side = 190 * scale;
              final middle = 230 * scale;

              // Fit all three frames, their buttons and the hover scale inside the panel.
              final phones = Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: gap,
                children: [_phone(0, side), _phone(1, middle), _phone(2, side)],
              );
              if (MediaQuery.sizeOf(context).width < PortfolioTokens.tablet) {
                return phones;
              }
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  phones,
                  for (final (index, label) in [
                    'Flutter',
                    'Firebase',
                    'BLoC',
                  ].indexed)
                    Positioned(
                      left: index == 0 ? 0 : null,
                      right: index == 0 ? null : 0,
                      top: index == 2 ? null : 22.0 + index * 24,
                      bottom: index == 2 ? 8 : null,
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _idle,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: PortfolioPalette.of(context).surface,
                              border: Border.all(
                                color: PortfolioPalette.of(context).border,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  color: PortfolioPalette.of(context).ink,
                                ),
                              ),
                            ),
                          ),
                          builder: (context, child) => Transform.translate(
                            offset: _reduced
                                ? Offset.zero
                                : _tilt * 9 +
                                      Offset(
                                        0,
                                        4 *
                                            math.sin(
                                              2 *
                                                  math.pi *
                                                  (_idle.value *
                                                          (index == 1 ? 2 : 1) +
                                                      index / 3),
                                            ),
                                      ),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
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
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) {
        if (!reduced) setState(() => _pressed = true);
      },
      onPointerUp: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      onPointerCancel: (_) {
        if (_pressed) setState(() => _pressed = false);
      },
      child: MouseRegion(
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
          duration: reduced ? Duration.zero : MotionTokens.hover,
          curve: Curves.easeOut,
          child: widget.child,
          builder: (context, value, child) {
            final progress = reduced ? 0.0 : value;
            return Transform.translate(
              offset: Offset(0, -8 * progress),
              child: AnimatedScale(
                scale: !reduced && _pressed ? .97 : 1 + .02 * progress,
                duration: reduced ? Duration.zero : MotionTokens.phonePress,
                curve: MotionTokens.spring,
                child: child,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PhoneScreen extends StatefulWidget {
  const _PhoneScreen({
    required this.entrance,
    required this.wakeAt,
    required this.asset,
  });

  final Animation<double> entrance;
  final Duration wakeAt;
  final Widget asset;

  @override
  State<_PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends State<_PhoneScreen>
    with SingleTickerProviderStateMixin {
  late final _hoverGlare = AnimationController(
    vsync: this,
    duration: MotionTokens.glare,
    value: 1,
  );

  @override
  void dispose() {
    _hoverGlare.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.asset;
    return MouseRegion(
      onEnter: (event) {
        if (event.kind == PointerDeviceKind.mouse) _hoverGlare.forward(from: 0);
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.entrance, _hoverGlare]),
        child: widget.asset,
        builder: (context, child) {
          final time =
              widget.entrance.value *
              _HeroCollageState._entranceTime.inMilliseconds;
          final sinceWake = time - widget.wakeAt.inMilliseconds;
          final wake = (sinceWake / MotionTokens.screenWake.inMilliseconds)
              .clamp(0.0, 1.0);
          final entranceGlare =
              ((sinceWake - MotionTokens.screenWake.inMilliseconds) /
                      MotionTokens.glare.inMilliseconds)
                  .clamp(0.0, 1.0);
          final glare = _hoverGlare.isAnimating
              ? _hoverGlare.value
              : entranceGlare;
          final flash = Curves.easeOut.transform(wake) * (1 - wake) * .16;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (wake < 1) ColoredBox(color: PortfolioPalette.light.ink),
              if (wake < 1) Opacity(opacity: wake, child: child) else child!,
              if (flash > 0)
                ColoredBox(
                  color: PortfolioPalette.light.bg.withValues(alpha: flash),
                ),
              if (glare > 0 && glare < 1)
                IgnorePointer(child: CustomPaint(painter: _GlassSweep(glare))),
            ],
          );
        },
      ),
    );
  }
}

class _GlassSweep extends CustomPainter {
  const _GlassSweep(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width * (progress * 2.6 - .8);
    final white = PortfolioPalette.light.bg;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader =
            LinearGradient(
              colors: [
                white.withValues(alpha: 0),
                white.withValues(alpha: .12),
                white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromLTWH(
                center - size.width * .35,
                0,
                size.width * .7,
                size.height,
              ),
            ),
    );
  }

  @override
  bool shouldRepaint(_GlassSweep oldDelegate) =>
      progress != oldDelegate.progress;
}
