import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';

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
  const CompanyLogo({required this.company, super.key});

  final String company;

  @override
  Widget build(BuildContext context) {
    const palette = PortfolioPalette.light;
    final name = company.trim();
    return AspectRatio(
      aspectRatio: 1,
      child: Semantics(
        image: true,
        label: '$company logo',
        excludeSemantics: true,
        child: ColoredBox(
          color: palette.surface,
          // A positioned image has no intrinsic size. The metadata sets the
          // row height, and the square takes its width from that height.
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    companyLogoAsset(company),
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => Center(
                      child: Text(
                        name.characters.firstOrNull?.toUpperCase() ?? '',
                        style: TextStyle(color: palette.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
