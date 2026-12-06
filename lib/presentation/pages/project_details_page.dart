import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/service_locator.dart';
import '../../core/theme/portfolio_tokens.dart';
import '../../domain/entities/project_entity.dart';
import '../bloc/project_bloc.dart';
import '../bloc/project_state.dart';
import '../widgets/lazy_video_player.dart';
import '../widgets/motion/motion_tokens.dart';
import '../widgets/section_reveal.dart';
import '../widgets/portfolio_design.dart';

Uri projectDetailsUri(String id) => Uri(pathSegments: ['', 'projects', id]);

Route<void>? projectDetailsRoute(RouteSettings settings) {
  final segments = Uri.tryParse(settings.name ?? '')?.pathSegments ?? [];
  if (segments.length != 2 ||
      segments.first != 'projects' ||
      segments.last.isEmpty) {
    return null;
  }

  final id = segments.last;
  return _ProjectMotionRoute(
    settings: settings,
    traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
    builder: (context) => BlocBuilder<ProjectBloc, ProjectState>(
      builder: (context, state) {
        final project = state is ProjectLoaded
            ? state.projects.where((project) => project.id == id).firstOrNull
            : null;
        if (project != null) {
          return ProjectDetailsPage(
            project: project,
            onApkDownload: () => getIt<FirebaseAnalytics>().logEvent(
              name: 'apk_download_clicked',
              parameters: {
                'project_id': project.id,
                'project_title': project.title,
              },
            ),
          );
        }

        final loading = state is ProjectInitial || state is ProjectLoading;
        return Scaffold(
          body: SafeArea(
            child: PortfolioWrapper(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: PortfolioTokens.group,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: PortfolioTokens.related,
                  children: [
                    PortfolioButton(
                      label: 'Back to Projects',
                      autofocus: true,
                      variant: PortfolioButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        loading ? 'Loading project…' : 'Project unavailable.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _ProjectMotionRoute extends MaterialPageRoute<void> {
  _ProjectMotionRoute({
    required super.settings,
    required super.traversalEdgeBehavior,
    required super.builder,
  });

  @override
  Duration get transitionDuration => MotionTokens.route;

  @override
  Duration get reverseTransitionDuration => MotionTokens.route;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final eased = animation.drive(CurveTween(curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: eased,
      child: AnimatedBuilder(
        animation: eased,
        child: child,
        builder: (context, child) =>
            ClipRect(clipper: _DetailClip(eased.value), child: child),
      ),
    );
  }
}

class _DetailClip extends CustomClipper<Rect> {
  const _DetailClip(this.progress);
  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width, size.height * (.15 + .85 * progress));

  @override
  bool shouldReclip(_DetailClip oldClipper) => progress != oldClipper.progress;
}

class ProjectDetailsPage extends StatelessWidget {
  const ProjectDetailsPage({
    required this.project,
    required this.onApkDownload,
    super.key,
  });

  final ProjectEntity project;
  final VoidCallback onApkDownload;

  void _showLaunchError(BuildContext context, String message) {
    if (!context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) {
      return;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openLink(BuildContext context, String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _showLaunchError(context, 'Link is not available.');
      return;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      _showLaunchError(context, 'Link format is invalid.');
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!context.mounted) {
        return;
      }
      if (!launched) {
        _showLaunchError(context, 'Unable to open the link.');
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }
      _showLaunchError(context, 'Failed to open link: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    final subtitle = project.subtitle.trim();
    final description = project.description.trim();
    final tags = project.techStack
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .join(' · ');
    final imageUrls = project.imageUrls
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .toList();
    final videoUrl = project.videoUrl.trim();
    final details = {
      'Challenge': project.challenge.trim(),
      'Solution': project.solution.trim(),
      'Impact': project.impact.trim(),
    };
    final github = project.githubUrl.trim();
    final demo = project.demoUrl.trim();
    final apk = project.apkData;
    final apkUrl = apk?.url.trim() ?? '';
    final apkMetadata = [
      if (apk != null && apk.version.trim().isNotEmpty)
        'Version ${apk.version.trim()}',
      if (apk != null) apk.size.trim(),
      if (apk != null) apk.date.trim(),
    ].where((part) => part.isNotEmpty).join(' · ');

    void close() => Navigator.of(context).pop();

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(
              top: PortfolioTokens.related,
              bottom: PortfolioTokens.subgroup,
            ),
            child: PortfolioWrapper(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: PortfolioTokens.group,
                children: [
                  PortfolioButton(
                    label: 'Back to Projects',
                    autofocus: true,
                    variant: PortfolioButtonVariant.secondary,
                    onPressed: close,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: PortfolioTokens.tight,
                    children: [
                      const SectionLabel('Project'),
                      SectionHeading(project.title, level: 1),
                      if (subtitle.isNotEmpty) Text(subtitle, style: body),
                      if (tags.isNotEmpty) Text(tags, style: body),
                    ],
                  ),
                  if (videoUrl.isNotEmpty)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: LazyVideoPlayer(
                        videoUrl: videoUrl,
                        thumbnailUrl: imageUrls.firstOrNull ?? '',
                      ),
                    ),
                  if (imageUrls.isNotEmpty)
                    SectionReveal(
                      staggered: true,
                      child: _ProjectScreenshots(
                        title: project.title,
                        imageUrls: imageUrls,
                      ),
                    ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: PortfolioTokens.related,
                      children: [
                        if (description.isNotEmpty)
                          Text(description, style: body),
                        for (final detail in details.entries)
                          if (detail.value.isNotEmpty)
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${detail.key}: ',
                                    style: TextStyle(
                                      color: palette.ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(text: detail.value),
                                ],
                              ),
                              style: body,
                            ),
                        Wrap(
                          spacing: PortfolioTokens.tight,
                          runSpacing: PortfolioTokens.tight,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (github.isNotEmpty)
                              PortfolioButton(
                                label: 'GitHub',
                                variant: PortfolioButtonVariant.secondary,
                                onPressed: () => _openLink(context, github),
                              ),
                            PortfolioButton(
                              label: 'Live Demo',
                              variant: PortfolioButtonVariant.secondary,
                              onPressed: demo.isEmpty
                                  ? null
                                  : () => _openLink(context, demo),
                            ),
                            if (apkUrl.isNotEmpty)
                              PortfolioButton(
                                label: 'Download APK',
                                onPressed: () {
                                  onApkDownload();
                                  _openLink(context, apkUrl);
                                },
                              ),
                            if (apkUrl.isNotEmpty && apkMetadata.isNotEmpty)
                              Text(apkMetadata, style: body),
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
      ),
    );
  }
}

class _ProjectScreenshots extends StatefulWidget {
  const _ProjectScreenshots({required this.title, required this.imageUrls});

  final String title;
  final List<String> imageUrls;

  @override
  State<_ProjectScreenshots> createState() => _ProjectScreenshotsState();
}

class _ProjectScreenshotsState extends State<_ProjectScreenshots> {
  final _scroll = ScrollController();
  bool _focused = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _scrollBy(double offset) {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final target = (position.pixels + offset).clamp(
      0.0,
      position.maxScrollExtent,
    );
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(target);
    } else {
      _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < PortfolioTokens.tablet;
    final tileWidth = compact ? 180.0 : 220.0;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _scrollBy(-tileWidth),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _scrollBy(tileWidth),
      },
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: Semantics(
          label: 'Project screenshots',
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: _focused
                  ? Border.all(color: palette.ink, width: 2)
                  : null,
            ),
            child: SizedBox(
              height: compact ? 280 : 340,
              child: Scrollbar(
                controller: _scroll,
                child: ListView.separated(
                  controller: _scroll,
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.imageUrls.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: PortfolioTokens.related),
                  itemBuilder: (context, index) => Semantics(
                    image: true,
                    label: '${widget.title} screenshot ${index + 1}',
                    child: SizedBox(
                      width: tileWidth,
                      child: ColoredBox(
                        color: palette.surface,
                        child: RevealStep(
                          delay: Duration(
                            milliseconds: (index * 70).clamp(0, 400),
                          ),
                          duration: MotionTokens.tint,
                          child: CachedNetworkImage(
                            imageUrl: widget.imageUrls[index],
                            fit: BoxFit.contain,
                            errorWidget: (_, _, _) => Center(
                              child: Text(
                                'Screenshot unavailable',
                                style: TextStyle(color: palette.body),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
