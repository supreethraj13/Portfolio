import 'dart:ui' show SemanticsRole;

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/service_locator.dart';
import '../../core/theme/portfolio_tokens.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/usecases/get_profile_use_case.dart';
import '../../domain/usecases/submit_lead_use_case.dart';
import '../bloc/project_bloc.dart';
import '../bloc/project_state.dart';
import '../widgets/company_logo.dart';
import '../widgets/contact_form.dart';
import '../widgets/hero_collage.dart';
import '../widgets/motion/floating_chip.dart';
import '../widgets/motion/motion_tokens.dart';
import '../widgets/motion/split_text_reveal.dart';
import '../widgets/project_list_card.dart';
import 'project_details_page.dart';
import '../widgets/portfolio_design.dart';
import '../widgets/portfolio_footer.dart';
import '../widgets/section_reveal.dart';
import '../widgets/skill_chip.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  static const List<Map<String, String>> _defaultAboutItems = [
    {
      'title': 'Education',
      'body':
          'Pursuing BE in Information Science at Sir M Visvesvaraya Institute of Technology (2023-2027) with 8.19 GPA, after scoring 86% at MES Kishore Kendra PU College.',
    },
    {
      'title': 'Leadership & Learning',
      'body':
          'Solved 200+ LeetCode problems, mentored 25+ students in Flutter during CSOC, and contributed to TechHub and GLUG workshops and ideathons.',
    },
    {
      'title': 'Skill Badge',
      'body': 'AI and Innovation: How MongoDB Enables a Resilient AI Strategy',
    },
  ];
  static const List<String> _defaultSkills = [
    'Flutter',
    'BLoC',
    'Firebase Firestore',
    'Provider',
    'Dart',
    'C/C++',
    'Python',
    'SQL',
    'Google Maps API',
    'SQLite',
    'MongoDB',
    'Git/GitHub',
  ];
  static const List<_ExperienceItem> _defaultExperiences = [
    _ExperienceItem(
      companyName: 'WhiterApps',
      role: 'Mobile App Developer Intern',
      time: 'Jan 2026 - Jul 2026',
      mode: 'Remote',
      points: [
        'Architecting scalable cross-platform applications using BLoC state management, reducing memory leaks by 15% and reducing unnecessary widget rebuilds across 4+ core app modules.',
        'Integrating Firebase services for real-time data synchronization, cloud storage, and secure authentication, improving user data-fetch latency by over 200ms.',
        'Engineered the ResumeBuilder application, embedding an on-device ATS scoring model into the core Flutter pipeline.',
        'Developed the robust admin panel for Shineetrip, streamlining backend content management and data monitoring workflows for the live production environment.',
      ],
    ),
  ];

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  final _homeKey = GlobalKey();
  late final _pageScroll = ScrollController()..addListener(_updateProgress);
  final _scrollProgress = ValueNotifier(0.0);
  final _hoveredSkill = ValueNotifier<int?>(null);

  void _updateProgress() {
    final extent = _pageScroll.position.maxScrollExtent;
    _scrollProgress.value = extent > 0
        ? (_pageScroll.offset / extent).clamp(0.0, 1.0)
        : 0;
  }

  @override
  void dispose() {
    _pageScroll.dispose();
    _scrollProgress.dispose();
    _hoveredSkill.dispose();
    super.dispose();
  }

  final _projectsKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _experienceKey = GlobalKey();
  final _skillsKey = GlobalKey();
  final _contactKey = GlobalKey();

  final _defaultResumeUrl =
      'https://drive.google.com/file/d/1eq772Rl_wuySqZ8ebj3BWSb_DAQO2ZHt/view?usp=drive_link';
  final _defaultGithubUrl = 'https://github.com/supreethraj13';
  final _defaultLinkedInUrl =
      'https://www.linkedin.com/in/supreeth-raj-42157929a';
  final _defaultEmail = 'supreethrajs@gmail.com';
  final _defaultPhone = '+91 7892496621';
  final _defaultLocation = 'Bengaluru';

  final GetProfileUseCase _getProfileUseCase = getIt<GetProfileUseCase>();
  final SubmitLeadUseCase _submitLeadUseCase = getIt<SubmitLeadUseCase>();
  final FirebaseAnalytics _analytics = getIt<FirebaseAnalytics>();
  late final Future<Map<String, dynamic>?> _profileFuture = _getProfileUseCase
      .call();

  Future<void> _scrollTo(GlobalKey key) async {
    final context = key.currentContext;
    if (context == null) {
      return;
    }
    await Scrollable.ensureVisible(
      context,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      alignment: 0.08,
    );
  }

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

  String? _extractGoogleDriveFileId(Uri uri) {
    if (!uri.host.contains('drive.google.com')) {
      return null;
    }

    final idFromQuery = uri.queryParameters['id']?.trim() ?? '';
    if (idFromQuery.isNotEmpty) {
      return idFromQuery;
    }

    final segments = uri.pathSegments;
    final fileIndex = segments.indexOf('d');
    if (fileIndex >= 0 && fileIndex + 1 < segments.length) {
      final id = segments[fileIndex + 1].trim();
      if (id.isNotEmpty) {
        return id;
      }
    }

    return null;
  }

  Uri _normalizeResumeUri(Uri uri) {
    final fileId = _extractGoogleDriveFileId(uri);
    if (fileId == null) {
      return uri;
    }
    return Uri.https('drive.google.com', '/file/d/$fileId/preview');
  }

  Future<void> _openExternalUrl(
    BuildContext context,
    String value, {
    bool resumeLink = false,
  }) async {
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
    final launchUri = resumeLink ? _normalizeResumeUri(uri) : uri;
    try {
      final launched = await launchUrl(
        launchUri,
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

  Widget _contactSection(BuildContext context, _ProfileContent profile) {
    final palette = PortfolioPalette.of(context);
    final width = MediaQuery.sizeOf(context).width;
    return RepaintBoundary(
      key: _contactKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Contact', 'Get in touch'),
          const SizedBox(height: PortfolioTokens.related),
          RevealStep(
            delay: RevealStep.contentDelay,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.contactIntro,
                  style: PortfolioTokens.body(
                    width,
                  ).copyWith(color: palette.body),
                ),
                const SizedBox(height: PortfolioTokens.related),
                Wrap(
                  spacing: PortfolioTokens.tight,
                  runSpacing: PortfolioTokens.tight,
                  children: [
                    for (final link in {
                      profile.email: Uri(
                        scheme: 'mailto',
                        path: profile.email,
                      ).toString(),
                      profile.phone: Uri(
                        scheme: 'tel',
                        path: profile.phone.replaceAll(' ', ''),
                      ).toString(),
                      'LinkedIn': profile.linkedInUrl,
                      'GitHub': profile.githubUrl,
                    }.entries)
                      PortfolioButton(
                        label: link.key,
                        variant: PortfolioButtonVariant.secondary,
                        onPressed: link.value.isEmpty
                            ? null
                            : () => _openExternalUrl(context, link.value),
                      ),
                  ],
                ),
                const SizedBox(height: PortfolioTokens.group),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ContactForm(submitLeadUseCase: _submitLeadUseCase),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroSection(BuildContext context, _ProfileContent profile) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final heading = PortfolioTokens.hero(width).copyWith(color: palette.ink);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    // Keep the role above 3:1 even at the start of the section fade.
    final roleColor = Theme.of(context).brightness == Brightness.light
        ? Color.lerp(palette.muted, palette.ink, .12)
        : palette.muted;

    final text = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            headingLevel: 1,
            label: '${profile.name} ${profile.role}',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SplitTextReveal(
                  profile.name,
                  style: heading,
                  letters: true,
                  distance: 24,
                ),
                SplitTextReveal(
                  profile.role,
                  style: heading,
                  endColor: roleColor,
                  distance: 24,
                  delay: MotionTokens.lineGap,
                ),
              ],
            ),
          ),
          const SizedBox(height: PortfolioTokens.related),
          Text(profile.summary, style: body),
          const SizedBox(height: PortfolioTokens.related),
          Wrap(
            spacing: PortfolioTokens.tight,
            runSpacing: PortfolioTokens.tight,
            children: [
              PortfolioButton(
                label: "Let's Connect",
                magnetic: true,
                onPressed: () => _scrollTo(_contactKey),
              ),
              PortfolioButton(
                label: 'View Resume',
                magnetic: true,
                trailingIcon: Icons.arrow_outward,
                variant: PortfolioButtonVariant.secondary,
                onPressed: profile.resumeUrl.isEmpty
                    ? null
                    : () => _openExternalUrl(
                        context,
                        profile.resumeUrl,
                        resumeLink: true,
                      ),
              ),
            ],
          ),
          const SizedBox(height: PortfolioTokens.group),
          Text(profile.location, style: body),
          Text(profile.email, style: body),
          Text(profile.phone, style: body),
        ],
      ),
    );

    return RepaintBoundary(
      key: _homeKey,
      child: SectionReveal(
        onLoad: true,
        staggered: true,
        duration: const Duration(milliseconds: 2100),
        child: width >= PortfolioTokens.desktop
            ? LayoutBuilder(
                builder: (context, constraints) {
                  final panelWidth =
                      (constraints.maxWidth - PortfolioTokens.group) * .60;
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: PortfolioTokens.group,
                    children: [
                      Expanded(child: text),
                      SizedBox(
                        width: panelWidth,
                        child: const HeroCollage(desktop: true),
                      ),
                    ],
                  );
                },
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: PortfolioTokens.group,
                children: [text, const HeroCollage(desktop: false)],
              ),
      ),
    );
  }

  Widget _aboutStory(BuildContext context, _ProfileContent profile) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    final heading = PortfolioTokens.smallHeading(
      width,
    ).copyWith(color: palette.ink, fontWeight: FontWeight.w600);
    Widget defaultPortrait() => Image.asset(
      'assets/images/supreeth_profile.jpg',
      fit: BoxFit.cover,
      semanticLabel: 'Portrait of ${profile.name}',
    );
    final portrait = AspectRatio(
      aspectRatio: 4 / 5,
      child: profile.aboutImageUrl.isEmpty
          ? defaultPortrait()
          : Image.network(
              profile.aboutImageUrl,
              fit: BoxFit.cover,
              semanticLabel: 'Portrait of ${profile.name}',
              errorBuilder: (_, _, _) => defaultPortrait(),
            ),
    );
    final intro = Text(
      profile.aboutIntro,
      style: PortfolioTokens.intro(width).copyWith(color: palette.ink),
    );

    return RepaintBoundary(
      key: _aboutKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PortfolioTokens.group,
        children: [
          _sectionTitle('Profile', 'About'),
          RevealStep(
            delay: RevealStep.contentDelay,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PortfolioTokens.group,
              children: [
                if (width >= PortfolioTokens.desktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: PortfolioTokens.group,
                    children: [
                      Expanded(flex: 3, child: portrait),
                      Expanded(flex: 5, child: intro),
                    ],
                  )
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: PortfolioTokens.related,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: portrait,
                      ),
                      intro,
                    ],
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: PortfolioTokens.related,
                  children: [
                    for (final item in profile.aboutItems)
                      if (width >= PortfolioTokens.tablet)
                        Row(
                          spacing: PortfolioTokens.related,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Semantics(
                                headingLevel: 3,
                                child: Text(item['title']!, style: heading),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: _markdownText(item['body']!, body),
                            ),
                          ],
                        )
                      else
                        Column(
                          spacing: PortfolioTokens.tight,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              headingLevel: 3,
                              child: Text(item['title']!, style: heading),
                            ),
                            _markdownText(item['body']!, body),
                          ],
                        ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _experienceStory(
    BuildContext context,
    List<_ExperienceItem> experiences,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    final heading = PortfolioTokens.smallHeading(
      width,
    ).copyWith(color: palette.ink, fontWeight: FontWeight.w600);

    var pointIndex = 1;
    return _editorialSection(
      key: _experienceKey,
      label: 'Work',
      title: 'Experience',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PortfolioTokens.group,
        children: [
          for (final experience in experiences)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PortfolioTokens.related,
              children: [
                RevealStep(
                  delay: RevealStep.contentDelay,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: PortfolioTokens.tight,
                      children: [
                        CompanyLogo(
                          company: experience.companyName,
                          logoUrl: experience.logoUrl,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Semantics(
                                headingLevel: 3,
                                child: Text(
                                  experience.companyName,
                                  style: heading,
                                ),
                              ),
                              Text(
                                experience.role,
                                style: body.copyWith(color: palette.ink),
                              ),
                              if (experience.time.isNotEmpty ||
                                  experience.mode.isNotEmpty)
                                Text(
                                  [experience.time, experience.mode]
                                      .where((value) => value.isNotEmpty)
                                      .join(' · '),
                                  style: body,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Semantics(
                  container: true,
                  explicitChildNodes: true,
                  role: SemanticsRole.list,
                  child: Column(
                    spacing: PortfolioTokens.tight,
                    children: [
                      for (final point in experience.points)
                        TimelineMotion(
                          delay:
                              RevealStep.contentDelay +
                              Duration(
                                milliseconds: (pointIndex++ * 90).clamp(0, 600),
                              ),
                          duration: MotionTokens.tint,
                          builder: (context, progress, child) {
                            final t = Curves.easeOutCubic.transform(progress);
                            return Transform.translate(
                              offset: Offset(-22 * (1 - t), 0),
                              child: Opacity(
                                opacity: .75 + .25 * t,
                                child: child,
                              ),
                            );
                          },
                          child: Semantics(
                            container: true,
                            role: SemanticsRole.listItem,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: PortfolioTokens.tight,
                              children: [
                                ExcludeSemantics(child: Text('•', style: body)),
                                Expanded(child: _markdownText(point, body)),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String label, String title) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: PortfolioTokens.tight,
    children: [
      RevealStep(child: SectionLabel(label)),
      RevealStep(delay: RevealStep.headingDelay, child: SectionHeading(title)),
    ],
  );

  Widget _editorialSection({
    required Key key,
    required String label,
    required String title,
    required Widget content,
  }) {
    final desktop = MediaQuery.sizeOf(context).width >= PortfolioTokens.desktop;
    final titleBlock = _sectionTitle(label, title);
    return RepaintBoundary(
      key: key,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PortfolioTokens.group,
              children: [
                Expanded(child: titleBlock),
                Expanded(flex: 2, child: content),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: PortfolioTokens.related,
              children: [titleBlock, content],
            ),
    );
  }

  Widget _markdownText(String text, TextStyle style) {
    final spans = <TextSpan>[];
    var bold = false;

    for (final part in text.split('**')) {
      if (part.isNotEmpty) {
        spans.add(
          TextSpan(
            text: part,
            style: bold ? const TextStyle(fontWeight: FontWeight.w600) : null,
          ),
        );
      }
      bold = !bold;
    }

    return Text.rich(TextSpan(style: style, children: spans));
  }

  Widget _skillsSection(List<String> skills) => _editorialSection(
    key: _skillsKey,
    label: 'Toolkit',
    title: 'Skills',
    content: Wrap(
      spacing: PortfolioTokens.tight,
      runSpacing: PortfolioTokens.tight,
      children: [
        for (var i = 0; i < skills.length; i++)
          RevealStep(
            delay:
                RevealStep.contentDelay +
                Duration(milliseconds: (i * 48).clamp(0, 700)),
            duration: const Duration(milliseconds: 600),
            child: FloatingChip(
              index: i,
              active: _hoveredSkill,
              child: SkillChip(name: _skillName(skills[i])),
            ),
          ),
      ],
    ),
  );

  String _skillName(String name) => switch (name.toLowerCase()) {
    'git' => 'Git',
    'github' => 'GitHub',
    'javascript' => 'JavaScript',
    'css' => 'CSS',
    _ => name,
  };

  void _logProjectOpen(ProjectEntity project) {
    _analytics.logEvent(
      name: 'project_expanded',
      parameters: {'project_id': project.id, 'project_title': project.title},
    );
  }

  Widget _projectSection() => RepaintBoundary(
    key: _projectsKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Portfolio', 'Projects'),
        const SizedBox(height: PortfolioTokens.group),
        RevealStep(delay: RevealStep.contentDelay, child: _projectGrid()),
      ],
    ),
  );

  Widget _projectGrid() {
    Widget buildProjectCards(
      BuildContext context,
      List<ProjectEntity> projects,
    ) {
      final desktop =
          MediaQuery.sizeOf(context).width >= PortfolioTokens.desktop;
      return LayoutBuilder(
        builder: (context, constraints) {
          const gap = PortfolioTokens.related;
          final cardWidth = desktop
              ? (constraints.maxWidth - gap) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: gap,
            runSpacing: PortfolioTokens.group,
            children: [
              for (final project in projects)
                SizedBox(
                  key: ValueKey(project.id),
                  width: cardWidth,
                  child: ProjectListCard(
                    project: project,
                    uri: projectDetailsUri(project.id),
                    onOpen: () => _logProjectOpen(project),
                  ),
                ),
            ],
          );
        },
      );
    }

    return BlocBuilder<ProjectBloc, ProjectState>(
      buildWhen: (previous, current) {
        if (previous.runtimeType != current.runtimeType) {
          return true;
        }
        if (previous is ProjectLoaded && current is ProjectLoaded) {
          return previous.projects != current.projects;
        }
        if (previous is ProjectError && current is ProjectError) {
          return previous.message != current.message;
        }
        return false;
      },
      builder: (context, state) {
        if (state is ProjectLoading || state is ProjectInitial) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is ProjectLoaded && state.projects.isNotEmpty) {
          return buildProjectCards(context, state.projects);
        }

        final message = state is ProjectError
            ? 'Projects couldn’t load. Please try again later.'
            : 'No projects are available yet.';
        final palette = PortfolioPalette.of(context);
        final width = MediaQuery.sizeOf(context).width;
        return Text(
          message,
          style: PortfolioTokens.body(width).copyWith(color: palette.body),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, String resumeUrl) {
    final palette = PortfolioPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    const inlineNavigationWidth = 1120;
    final compact =
        width < inlineNavigationWidth ||
        MediaQuery.textScalerOf(context).scale(14) > 16;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final items = _navItems();

    return AppBar(
      flexibleSpace: MediaQuery.disableAnimationsOf(context)
          ? null
          : Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: ValueListenableBuilder<double>(
                  valueListenable: _scrollProgress,
                  builder: (context, progress, child) => FractionallySizedBox(
                    widthFactor: progress,
                    alignment: Alignment.centerLeft,
                    child: child,
                  ),
                  child: SizedBox(
                    height: 2,
                    child: ColoredBox(color: palette.ink),
                  ),
                ),
              ),
            ),
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 0,
      toolbarHeight: 64,
      backgroundColor: palette.bg,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: PortfolioWrapper(
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Supreeth Raj',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PortfolioTokens.smallHeading(
                  width,
                ).copyWith(fontWeight: FontWeight.w600, color: palette.ink),
              ),
            ),
            Semantics(
              container: true,
              label: 'Main navigation',
              role: SemanticsRole.navigation,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (compact)
                    PopupMenuButton<_NavItem>(
                      tooltip: 'Open navigation menu',
                      icon: const Icon(Icons.menu),
                      color: palette.surface,
                      iconColor: palette.ink,
                      requestFocus: true,
                      elevation: 0,
                      surfaceTintColor: Colors.transparent,
                      popUpAnimationStyle: reduceMotion
                          ? AnimationStyle.noAnimation
                          : null,
                      style: IconButton.styleFrom(foregroundColor: palette.ink)
                          .copyWith(
                            side: WidgetStateProperty.resolveWith(
                              (states) => states.contains(WidgetState.focused)
                                  ? BorderSide(color: palette.ink, width: 2)
                                  : BorderSide.none,
                            ),
                          ),
                      onSelected: (item) => item.onTap(),
                      itemBuilder: (_) => [
                        for (final item in items)
                          PopupMenuItem(
                            value: item,
                            child: _MenuNavLabel(
                              item.label,
                              color: palette.ink,
                              duration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 280),
                            ),
                          ),
                      ],
                    )
                  else
                    for (final item in items)
                      TextButton(
                        onPressed: item.onTap,
                        style:
                            TextButton.styleFrom(
                              foregroundColor: palette.ink,
                              minimumSize: const Size(44, 44),
                              animationDuration: reduceMotion
                                  ? Duration.zero
                                  : const Duration(milliseconds: 400),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              textStyle: PortfolioTokens.body(width),
                            ).copyWith(
                              side: WidgetStateProperty.resolveWith(
                                (states) => states.contains(WidgetState.focused)
                                    ? BorderSide(color: palette.ink, width: 2)
                                    : BorderSide.none,
                              ),
                              foregroundBuilder: (context, states, child) =>
                                  _NavUnderline(
                                    visible:
                                        states.contains(WidgetState.hovered) ||
                                        states.contains(WidgetState.focused),
                                    color: palette.ink,
                                    duration: reduceMotion
                                        ? Duration.zero
                                        : const Duration(milliseconds: 280),
                                    child: child!,
                                  ),
                            ),
                        child: Text(item.label),
                      ),
                  IconButton(
                    onPressed: () => _toggleTheme(context),
                    tooltip: isDark
                        ? 'Switch to light mode'
                        : 'Switch to dark mode',
                    icon: AnimatedSwitcher(
                      duration: reduceMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 400),
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: RotationTransition(
                          turns: Tween<double>(
                            begin: -.18,
                            end: 0,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: Icon(
                        isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        key: ValueKey(isDark),
                      ),
                    ),
                    style: IconButton.styleFrom(foregroundColor: palette.ink)
                        .copyWith(
                          side: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.focused)
                                ? BorderSide(color: palette.ink, width: 2)
                                : BorderSide.none,
                          ),
                        ),
                  ),
                  const SizedBox(width: PortfolioTokens.tight),
                  PortfolioButton(
                    label: 'Resume',
                    magnetic: true,
                    onPressed: resumeUrl.isEmpty
                        ? null
                        : () => _openExternalUrl(
                            context,
                            resumeUrl,
                            resumeLink: true,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_NavItem> _navItems() {
    return [
      _NavItem('Home', () => _scrollTo(_homeKey)),
      _NavItem('Projects', () => _scrollTo(_projectsKey)),
      _NavItem('About', () => _scrollTo(_aboutKey)),
      _NavItem('Experience', () => _scrollTo(_experienceKey)),
      _NavItem('Skills', () => _scrollTo(_skillsKey)),
      _NavItem('Contact', () => _scrollTo(_contactKey)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final sectionSpace = PortfolioTokens.sectionSpace(width);
    final palette = PortfolioPalette.of(context);
    final fallbackProfile = _ProfileContent(
      name: 'L D Supreeth Raj',
      role: 'Flutter App Developer',
      summary:
          'I build scalable Flutter applications with BLoC and Firebase, focused on performance, reliability, and impactful user experiences.',
      location: _defaultLocation,
      email: _defaultEmail,
      phone: _defaultPhone,
      resumeUrl: _defaultResumeUrl,
      githubUrl: _defaultGithubUrl,
      linkedInUrl: _defaultLinkedInUrl,
      contactIntro:
          'Open to internships and collaboration opportunities. Reach out and I will get back quickly.',
      aboutImageUrl: '',
      aboutIntro:
          'I’m pursuing a BE in Information Science. I’ve mentored students in Flutter and contributed to TechHub and GLUG workshops and ideathons.',
      skills: PortfolioPage._defaultSkills,
      aboutItems: PortfolioPage._defaultAboutItems,
      experiences: PortfolioPage._defaultExperiences,
    );

    return FutureBuilder<Map<String, dynamic>?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final profile = _ProfileContent.fromMap(snapshot.data, fallbackProfile);
        final resumeUri = Uri.tryParse(profile.resumeUrl);

        return Scaffold(
          appBar: _buildAppBar(context, profile.resumeUrl),
          backgroundColor: PortfolioPalette.of(context).bg,
          body: Stack(
            children: [
              SingleChildScrollView(
                controller: _pageScroll,
                child: Column(
                  spacing: sectionSpace,
                  children: [
                    Semantics(
                      container: true,
                      explicitChildNodes: true,
                      role: SemanticsRole.main,
                      child: Column(
                        spacing: sectionSpace,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: sectionSpace),
                            child: PortfolioWrapper(
                              child: Column(
                                spacing: sectionSpace,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _heroSection(context, profile),
                                  SectionReveal(
                                    staggered: true,
                                    duration: const Duration(
                                      milliseconds: 1160,
                                    ),
                                    child: _projectSection(),
                                  ),
                                  SectionReveal(
                                    staggered: true,
                                    duration: const Duration(
                                      milliseconds: 1160,
                                    ),
                                    child: _aboutStory(context, profile),
                                  ),
                                  SectionReveal(
                                    staggered: true,
                                    duration: const Duration(
                                      milliseconds: 1360,
                                    ),
                                    child: _experienceStory(
                                      context,
                                      profile.experiences,
                                    ),
                                  ),
                                  SectionReveal(
                                    staggered: true,
                                    duration: const Duration(
                                      milliseconds: 1360,
                                    ),
                                    child: _skillsSection(profile.skills),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          ColoredBox(
                            color: palette.surface,
                            child: PortfolioWrapper(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: PortfolioTokens.group,
                                ),
                                child: SectionReveal(
                                  staggered: true,
                                  duration: const Duration(milliseconds: 1160),
                                  child: _contactSection(context, profile),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SectionReveal(
                      child: PortfolioFooter(
                        name: profile.name,
                        github: Uri.tryParse(profile.githubUrl),
                        linkedIn: Uri.tryParse(profile.linkedInUrl),
                        resume: resumeUri == null
                            ? null
                            : _normalizeResumeUri(resumeUri),
                        onContact: () => _scrollTo(_contactKey),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MenuNavLabel extends StatefulWidget {
  const _MenuNavLabel(
    this.label, {
    required this.color,
    required this.duration,
  });

  final String label;
  final Color color;
  final Duration duration;

  @override
  State<_MenuNavLabel> createState() => _MenuNavLabelState();
}

class _MenuNavLabelState extends State<_MenuNavLabel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final focused = Focus.maybeOf(context)?.hasFocus ?? false;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _NavUnderline(
          visible: _hovered || focused,
          color: widget.color,
          duration: widget.duration,
          child: Text(widget.label, style: TextStyle(color: widget.color)),
        ),
      ),
    );
  }
}

class _NavUnderline extends StatelessWidget {
  const _NavUnderline({
    required this.visible,
    required this.color,
    required this.duration,
    required this.child,
  });

  final bool visible;
  final Color color;
  final Duration duration;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Padding(padding: const EdgeInsets.only(bottom: 3), child: child),
      Positioned(
        left: 0,
        right: 0,
        bottom: 0,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: visible ? 1 : 0),
          duration: duration,
          curve: Curves.easeOutCubic,
          child: SizedBox(height: 1, child: ColoredBox(color: color)),
          builder: (context, value, child) => Transform.scale(
            alignment: Alignment.centerLeft,
            scaleX: value,
            child: child,
          ),
        ),
      ),
    ],
  );
}

class _NavItem {
  const _NavItem(this.label, this.onTap);

  final String label;
  final Future<void> Function() onTap;
}

class _ExperienceItem {
  const _ExperienceItem({
    required this.companyName,
    required this.role,
    required this.time,
    required this.mode,
    required this.points,
    this.logoUrl = '',
  });

  final String companyName;
  final String logoUrl;
  final String role;
  final String time;
  final String mode;
  final List<String> points;
}

class _ProfileContent {
  const _ProfileContent({
    required this.name,
    required this.role,
    required this.summary,
    required this.location,
    required this.email,
    required this.phone,
    required this.resumeUrl,
    required this.githubUrl,
    required this.linkedInUrl,
    required this.contactIntro,
    required this.aboutImageUrl,
    required this.aboutIntro,
    required this.skills,
    required this.aboutItems,
    required this.experiences,
  });

  final String name;
  final String role;
  final String summary;
  final String location;
  final String email;
  final String phone;
  final String resumeUrl;
  final String githubUrl;
  final String linkedInUrl;
  final String contactIntro;
  final String aboutImageUrl;
  final String aboutIntro;
  final List<String> skills;
  final List<Map<String, String>> aboutItems;
  final List<_ExperienceItem> experiences;

  factory _ProfileContent.fromMap(
    Map<String, dynamic>? raw,
    _ProfileContent fallback,
  ) {
    final source = raw ?? const <String, dynamic>{};
    return _ProfileContent(
      name: _string(source['name'], fallback.name),
      role: _string(source['role'], fallback.role),
      summary: _string(source['summary'], fallback.summary),
      location: _string(source['location'], fallback.location),
      email: _string(source['email'], fallback.email),
      phone: _string(source['phone'], fallback.phone),
      resumeUrl: _string(source['resumeUrl'], fallback.resumeUrl),
      githubUrl: _string(source['githubUrl'], fallback.githubUrl),
      linkedInUrl: _string(source['linkedInUrl'], fallback.linkedInUrl),
      contactIntro: _string(source['contactIntro'], fallback.contactIntro),
      aboutImageUrl: _string(source['aboutImageUrl'], fallback.aboutImageUrl),
      aboutIntro: _string(source['aboutIntro'], fallback.aboutIntro),
      skills: _stringList(source['skills'], fallback.skills),
      aboutItems: _aboutList(source['aboutItems'], fallback.aboutItems),
      experiences: _experienceList(source['experiences'], fallback.experiences),
    );
  }

  static String _string(Object? value, String fallback) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  static List<String> _stringList(Object? value, List<String> fallback) {
    if (value is! List) {
      return fallback;
    }
    final mapped = value
        .map((item) => item.toString().trim())
        .where((item) => item.isNotEmpty)
        .toList();
    return mapped.isEmpty ? fallback : mapped;
  }

  static List<Map<String, String>> _aboutList(
    Object? value,
    List<Map<String, String>> fallback,
  ) {
    if (value is! List) {
      return fallback;
    }
    final mapped = <Map<String, String>>[];
    for (final item in value) {
      if (item is! Map) {
        continue;
      }
      final title = item['title']?.toString().trim() ?? '';
      final body = item['body']?.toString().trim() ?? '';
      if (title.isEmpty || body.isEmpty) {
        continue;
      }
      mapped.add({'title': title, 'body': body});
    }
    return mapped.isEmpty ? fallback : mapped;
  }

  static List<String> _experiencePoints(String about) {
    // Legacy profile entries use inline markers such as "1> ...2> ...".
    final markers = RegExp(r'(\d+)\s*>\s*').allMatches(about).toList();
    if (markers.isEmpty || markers.first.start != 0) return [about];

    final points = <String>[];
    for (var i = 0; i < markers.length; i++) {
      final marker = markers[i];
      if (int.tryParse(marker.group(1)!) != i + 1) return [about];
      final end = i + 1 < markers.length ? markers[i + 1].start : about.length;
      final point = about.substring(marker.end, end).trim();
      if (point.isEmpty) return [about];
      points.add(point);
    }
    return points;
  }

  static List<_ExperienceItem> _experienceList(
    Object? value,
    List<_ExperienceItem> fallback,
  ) {
    if (value is! List) {
      return fallback;
    }
    final mapped = <_ExperienceItem>[];
    for (final item in value) {
      if (item is! Map) {
        continue;
      }
      final companyName = item['companyName']?.toString().trim() ?? '';
      final role = item['role']?.toString().trim() ?? '';
      final time = item['time']?.toString().trim() ?? '';
      final mode = item['mode']?.toString().trim() ?? '';
      final about = item['about']?.toString().trim() ?? '';
      if (companyName.isEmpty || role.isEmpty || about.isEmpty) {
        continue;
      }
      mapped.add(
        _ExperienceItem(
          companyName: companyName,
          logoUrl: item['logoUrl']?.toString().trim() ?? '',
          role: role,
          time: time,
          mode: mode,
          points: _experiencePoints(about),
        ),
      );
    }
    return mapped.isEmpty ? fallback : mapped;
  }
}

void _toggleTheme(BuildContext context) {
  final manager = AdaptiveTheme.of(context);
  if (manager.mode == AdaptiveThemeMode.dark) {
    manager.setLight();
    return;
  }
  manager.setDark();
}
