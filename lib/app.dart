import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'presentation/bloc/project_bloc.dart';
import 'presentation/bloc/project_event.dart';
import 'presentation/pages/portfolio_page.dart';
import 'presentation/pages/project_details_page.dart';
import 'presentation/widgets/motion/motion_tokens.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProjectBloc>()..add(const LoadProjects()),
      child: AdaptiveTheme(
        light: AppTheme.lightTheme,
        dark: AppTheme.darkTheme,
        initial: AdaptiveThemeMode.light,
        builder: (theme, darkTheme) {
          return Builder(
            builder: (context) {
              final mode = AdaptiveTheme.of(context).mode;
              final themeMode = mode == AdaptiveThemeMode.dark
                  ? ThemeMode.dark
                  : mode == AdaptiveThemeMode.light
                  ? ThemeMode.light
                  : ThemeMode.system;
              return MaterialApp(
                title: 'Developer Portfolio',
                debugShowCheckedModeBanner: false,
                theme: theme,
                darkTheme: darkTheme,
                themeMode: themeMode,
                themeAnimationDuration:
                    MediaQuery.maybeDisableAnimationsOf(context) == true
                    ? Duration.zero
                    : MotionTokens.theme,
                themeAnimationCurve: Curves.easeOutCubic,
                home: const PortfolioPage(),
                builder: (context, child) => _ThemeFade(child: child!),
                onGenerateRoute: projectDetailsRoute,
              );
            },
          );
        },
      ),
    );
  }
}

class _ThemeFade extends StatefulWidget {
  const _ThemeFade({required this.child});
  final Widget child;

  @override
  State<_ThemeFade> createState() => _ThemeFadeState();
}

class _ThemeFadeState extends State<_ThemeFade>
    with SingleTickerProviderStateMixin {
  late final _fade = AnimationController(
    vsync: this,
    duration: MotionTokens.theme,
    value: 1,
  );
  Brightness? _brightness;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final brightness = Theme.of(context).brightness;
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.value = 1;
    } else if (_brightness != null && _brightness != brightness) {
      _fade.forward(from: .82);
    }
    _brightness = brightness;
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _fade, child: widget.child);
}
