import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({
    required this.width,
    required this.label,
    required this.child,
    super.key,
  });

  final double width;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bezel = math.max(4.0, width * .035);
    final colors = (
      body: dark ? PortfolioPalette.darkPhoneBezel : PortfolioPalette.light.ink,
      edge: dark
          ? PortfolioPalette.dark.border
          : PortfolioPalette.light.inkSoft,
      camera: PortfolioPalette.light.ink,
    );

    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            width: width,
            height: width * 19 / 9,
            child: CustomPaint(
              painter: _PhonePainter(colors, foreground: false),
              foregroundPainter: _PhonePainter(colors, foreground: true),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: bezel + width * .012,
                  vertical: bezel,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    math.max(0, width * .14 - bezel),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _PhoneColors = ({Color body, Color edge, Color camera});

class _PhonePainter extends CustomPainter {
  const _PhonePainter(this.colors, {required this.foreground});

  final _PhoneColors colors;
  final bool foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final radius = width * .14;
    final bezel = math.max(4.0, width * .035);
    final thickness = .012 * width;
    // Leave paint space for the buttons outside the chassis.
    final chassis = Rect.fromLTRB(thickness, 0, width - thickness, height);
    final body = RRect.fromRectAndRadius(chassis, Radius.circular(radius));
    final edge = Paint()
      ..color = colors.edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5;

    if (foreground) {
      final screen = RRect.fromRectAndRadius(
        chassis.deflate(bezel),
        Radius.circular(math.max(0, radius - bezel)),
      );
      canvas.drawRRect(screen, edge);
      final cameraRadius = width * .045 / 2;
      final camera = Offset(width / 2, bezel + .03 * width + cameraRadius);
      canvas.drawCircle(camera, cameraRadius, Paint()..color = colors.camera);
      canvas.drawCircle(camera, cameraRadius, edge);
      return;
    }

    final fill = Paint()..color = colors.body;
    final buttonRadius = Radius.circular((width * .009).clamp(1.0, 2.0));
    canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        .18 * height,
        2 * thickness,
        .26 * height,
        buttonRadius,
      ),
      fill,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(
        width - 2 * thickness,
        .22 * height,
        width,
        .30 * height,
        buttonRadius,
      ),
      fill,
    );
    canvas.drawRRect(body, fill);
    canvas.drawRRect(body.deflate(.25), edge);
  }

  @override
  bool shouldRepaint(_PhonePainter oldDelegate) =>
      colors != oldDelegate.colors || foreground != oldDelegate.foreground;
}
