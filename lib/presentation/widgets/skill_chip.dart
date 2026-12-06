import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';

class SkillChip extends StatelessWidget {
  const SkillChip({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PortfolioTokens.related,
          vertical: PortfolioTokens.tight,
        ),
        child: Text(
          name,
          style: PortfolioTokens.body(
            MediaQuery.sizeOf(context).width,
          ).copyWith(color: palette.ink),
        ),
      ),
    );
  }
}
