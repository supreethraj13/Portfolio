import 'dart:ui' show SemanticsRole;

import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'portfolio_design.dart';

class PortfolioFooter extends StatelessWidget {
  const PortfolioFooter({
    required this.name,
    required this.github,
    required this.linkedIn,
    required this.resume,
    required this.onContact,
    super.key,
  });

  final String name;
  final Uri? github;
  final Uri? linkedIn;
  final Uri? resume;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    final body = PortfolioTokens.body(MediaQuery.sizeOf(context).width);
    final links = {'GitHub': github, 'LinkedIn': linkedIn, 'Resume': resume};

    final linkStyle =
        TextButton.styleFrom(
          foregroundColor: palette.ink,
          animationDuration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 400),
          textStyle: body,
          minimumSize: const Size(
            PortfolioTokens.tapTarget,
            PortfolioTokens.tapTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: PortfolioTokens.tight,
          ),
        ).copyWith(
          side: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.focused)
                ? BorderSide(color: palette.ink, width: 2)
                : BorderSide.none,
          ),
        );

    return Semantics(
      container: true,
      role: SemanticsRole.contentInfo,
      child: ColoredBox(
        color: palette.surface,
        child: PortfolioWrapper(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: PortfolioTokens.subgroup,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PortfolioTokens.group,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: PortfolioTokens.related,
                  children: [
                    const SectionHeading(
                      'Open to internships and collaboration',
                    ),
                    PortfolioButton(
                      label: 'Get in touch',
                      onPressed: onContact,
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: PortfolioTokens.related,
                    runSpacing: PortfolioTokens.tight,
                    children: [
                      Text(
                        '© ${DateTime.now().year} $name',
                        style: body.copyWith(color: palette.body),
                      ),
                      Wrap(
                        spacing: PortfolioTokens.tight,
                        children: [
                          for (final entry in links.entries)
                            if (entry.value case final Uri uri
                                when uri.scheme == 'https' ||
                                    uri.scheme == 'http')
                              Link(
                                uri: uri,
                                target: LinkTarget.blank,
                                builder: (context, followLink) => TextButton(
                                  onPressed: followLink,
                                  style: linkStyle,
                                  child: Text(entry.key),
                                ),
                              ),
                        ],
                      ),
                    ],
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
