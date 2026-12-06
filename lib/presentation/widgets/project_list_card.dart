import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/theme/portfolio_tokens.dart';
import '../../domain/entities/project_entity.dart';

class ProjectListCard extends StatefulWidget {
  const ProjectListCard({
    required this.project,
    required this.uri,
    required this.onOpen,
    super.key,
  });

  final ProjectEntity project;
  final Uri uri;
  final VoidCallback onOpen;

  @override
  State<ProjectListCard> createState() => _ProjectListCardState();
}

class _ProjectListCardState extends State<ProjectListCard> {
  final _focus = FocusNode();
  bool _focused = false;
  bool _hovered = false;

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _open(FollowLink? followLink) {
    _focus.requestFocus();
    widget.onOpen();
    followLink?.call();
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final category = project.techStack
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .join(' · ');

    return Link(
      uri: widget.uri,
      builder: (context, followLink) => Semantics(
        container: true,
        label: project.title,
        link: kIsWeb ? null : true,
        onTap: () => _open(followLink),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: _focus,
            onFocusChange: (focused) => setState(() => _focused = focused),
            onHover: (hovered) => setState(() => _hovered = hovered),
            onTap: () => _open(followLink),
            excludeFromSemantics: true,
            mouseCursor: SystemMouseCursors.click,
            splashFactory: NoSplash.splashFactory,
            overlayColor: const WidgetStatePropertyAll(Colors.transparent),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: _focused
                    ? Border.all(color: palette.ink, width: 2)
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRect(
                    child: AnimatedScale(
                      scale: !reduceMotion && _hovered ? 1.03 : 1,
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      child: _ProjectCover(project: project),
                    ),
                  ),
                  const SizedBox(height: PortfolioTokens.tight),
                  ExcludeSemantics(
                    child: Text(
                      project.title,
                      style: PortfolioTokens.smallHeading(
                        width,
                      ).copyWith(color: palette.ink),
                    ),
                  ),
                  if (category.isNotEmpty)
                    Text(
                      category,
                      style: PortfolioTokens.body(
                        width,
                      ).copyWith(color: palette.body),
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

class _ProjectCover extends StatelessWidget {
  const _ProjectCover({required this.project});

  final ProjectEntity project;

  @override
  Widget build(BuildContext context) {
    final palette = PortfolioPalette.of(context);
    final screenshot = project.imageUrls
        .map((url) => url.trim())
        .where((url) => url.isNotEmpty)
        .firstOrNull;
    final videoId = screenshot == null
        ? YoutubePlayerController.convertUrlToId(project.videoUrl.trim())
        : null;
    final cover =
        screenshot ??
        (videoId == null
            ? null
            : YoutubePlayerController.getThumbnail(
                videoId: videoId,
                quality: ThumbnailQuality.high,
                webp: false,
              ));
    final alt = screenshot != null
        ? '${project.title} screenshot 1'
        : '${project.title} video thumbnail';
    final placeholder = Center(
      child: Text(
        'Cover unavailable',
        style: PortfolioTokens.body(
          MediaQuery.sizeOf(context).width,
        ).copyWith(color: palette.body),
      ),
    );

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ColoredBox(
        color: palette.surface,
        child: cover == null
            ? placeholder
            : CachedNetworkImage(
                imageUrl: cover,
                imageBuilder: (context, provider) => _CoverImage(
                  key: ValueKey(cover),
                  provider: provider,
                  alt: alt,
                  isScreenshot: screenshot != null,
                ),
                errorWidget: (_, _, _) => placeholder,
              ),
      ),
    );
  }
}

class _CoverImage extends StatefulWidget {
  const _CoverImage({
    required this.provider,
    required this.alt,
    required this.isScreenshot,
    super.key,
  });

  final ImageProvider provider;
  final String alt;
  final bool isScreenshot;

  @override
  State<_CoverImage> createState() => _CoverImageState();
}

class _CoverImageState extends State<_CoverImage> {
  ImageStream? _stream;
  bool _portrait = false;

  late final _listener = ImageStreamListener((info, synchronous) {
    final portrait = info.image.height > info.image.width;
    info.dispose();
    if (_portrait != portrait) {
      if (synchronous) {
        _portrait = portrait;
      } else {
        setState(() => _portrait = portrait);
      }
    }
  }, onError: (_, _) {});

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.isScreenshot) return;
    _stream?.removeListener(_listener);
    _stream = widget.provider.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: _portrait
        ? const EdgeInsets.all(PortfolioTokens.tight)
        : EdgeInsets.zero,
    child: Semantics(
      container: true,
      image: true,
      label: widget.alt,
      child: Image(
        image: widget.provider,
        fit: _portrait ? BoxFit.contain : BoxFit.cover,
        excludeFromSemantics: true,
      ),
    ),
  );
}
