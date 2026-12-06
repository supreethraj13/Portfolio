import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';
import 'motion/magnetic.dart';
import 'motion/split_text_reveal.dart';

class PortfolioWrapper extends StatelessWidget {
  const PortfolioWrapper({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gutter = PortfolioTokens.gutter(MediaQuery.sizeOf(context).width);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PortfolioTokens.maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
      ),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(dimension: 6, child: ColoredBox(color: palette.ink)),
        const SizedBox(width: PortfolioTokens.tight),
        Flexible(
          child: Text(
            label.toUpperCase(),
            semanticsLabel: label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: palette.inkSoft,
            ),
          ),
        ),
      ],
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {this.level = 2, super.key});

  final String title;
  final int level;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    final style = PortfolioTokens.heading(
      MediaQuery.sizeOf(context).width,
    ).copyWith(color: palette.ink);
    return Semantics(
      headingLevel: level,
      label: title,
      excludeSemantics: true,
      child: level == 2
          ? SplitTextReveal(title, style: style, lastWordColor: palette.body)
          : Text(title, style: style),
    );
  }
}

enum PortfolioButtonVariant { primary, secondary }

class PortfolioButton extends StatelessWidget {
  const PortfolioButton({
    required this.label,
    required this.onPressed,
    this.variant = PortfolioButtonVariant.primary,
    this.trailingIcon,
    this.autofocus = false,
    this.magnetic = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final PortfolioButtonVariant variant;
  final IconData? trailingIcon;
  final bool autofocus;
  final bool magnetic;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    final primary = variant == PortfolioButtonVariant.primary;
    final foreground = primary ? palette.bg : palette.ink;
    final background = primary ? palette.ink : palette.secondary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final button = TextButton(
      onPressed: onPressed,
      autofocus: autofocus,
      style:
          TextButton.styleFrom(
            foregroundColor: foreground,
            backgroundColor: background,
            disabledForegroundColor: foreground.withValues(alpha: .55),
            disabledBackgroundColor: background.withValues(alpha: .45),
            minimumSize: const Size(
              PortfolioTokens.tapTarget,
              PortfolioTokens.tapTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            textStyle: PortfolioTokens.body(
              MediaQuery.sizeOf(context).width,
            ).copyWith(fontWeight: FontWeight.w600),
            animationDuration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 400),
          ).copyWith(
            side: WidgetStateProperty.resolveWith(
              (states) => states.contains(WidgetState.focused)
                  ? BorderSide(color: foreground, width: 2)
                  : BorderSide.none,
            ),
            foregroundBuilder: (context, states, child) => AnimatedSlide(
              offset:
                  !reduceMotion &&
                      !states.contains(WidgetState.disabled) &&
                      states.contains(WidgetState.hovered)
                  ? const Offset(.035, 0)
                  : Offset.zero,
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              child: child,
            ),
          ),
      child: trailingIcon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label)),
                const SizedBox(width: PortfolioTokens.tight),
                Icon(trailingIcon, size: 16),
              ],
            ),
    );
    return magnetic && onPressed != null ? Magnetic(child: button) : button;
  }
}
