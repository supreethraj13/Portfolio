import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'motion/hover_pose.dart';
import 'motion/motion_tokens.dart';
import 'section_reveal.dart';

const _companyLogoAliases = {
  'whiterapps': 'whiterapps.png',
  'dotsin': 'dotsin.png',
};

String companyLogoAsset(String company) {
  final slug = company.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
  final file = _companyLogoAliases[slug] ?? '$slug.png';
  return 'assets/images/companies/$file';
}

class CompanyLogo extends StatelessWidget {
  const CompanyLogo({required this.company, this.logoUrl = '', super.key});

  final String company;
  final String logoUrl;

  @override
  Widget build(BuildContext context) {
    const palette = PortfolioPalette.light;
    final name = company.trim();
    Widget assetLogo() => Image.asset(
      companyLogoAsset(company),
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Center(
        child: Text(
          name.characters.firstOrNull?.toUpperCase() ?? '',
          style: TextStyle(color: palette.ink),
        ),
      ),
    );
    return AspectRatio(
      aspectRatio: 1,
      child: TimelineMotion(
        delay: RevealStep.contentDelay,
        duration: MotionTokens.text,
        builder: (context, progress, child) {
          final spring = MotionTokens.spring.transform(progress);
          return Transform.rotate(
            angle: -(1 - spring) * math.pi / 30,
            child: Transform.scale(scale: .7 + .3 * spring, child: child),
          );
        },
        child: HoverPose(
          angle: math.pi / 30,
          child: Semantics(
            image: true,
            label: '$company logo',
            excludeSemantics: true,
            child: ColoredBox(
              color: Colors.transparent,
              // A positioned image has no intrinsic size. The metadata sets the
              // row height, and the square takes its width from that height.
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: logoUrl.trim().isEmpty
                          ? assetLogo()
                          : Image.network(
                              logoUrl.trim(),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => assetLogo(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
