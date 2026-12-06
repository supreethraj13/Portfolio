import 'dart:ui' show SemanticsRole;

import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/di/service_locator.dart';
import '../../core/theme/portfolio_tokens.dart';
import '../../domain/entities/apk_data.dart';
import '../../domain/entities/project_entity.dart';
import '../../domain/usecases/get_profile_use_case.dart';
import '../../domain/usecases/submit_lead_use_case.dart';
import '../bloc/project_bloc.dart';
import '../bloc/project_state.dart';
import '../widgets/contact_form.dart';
import '../widgets/project_list_card.dart';
import 'project_details_page.dart';
import '../widgets/portfolio_design.dart';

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

  Widget _sectionContainer({
    required BuildContext context,
    required Key key,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return RepaintBoundary(
      key: key,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: isDark ? const Color(0xCC141C2B) : const Color(0xF7FFFFFF),
          border: Border.all(
            color: isDark ? const Color(0xFF2A3650) : const Color(0xFFD3DCF3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              label: title,
              child: Text(
                title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }

  Widget _heroSection(BuildContext context, _ProfileContent profile) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final heading = PortfolioTokens.hero(width).copyWith(color: palette.ink);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    // Darken the light muted token slightly for 3:1 contrast on white.
    final roleColor = Theme.of(context).brightness == Brightness.light
        ? Color.lerp(palette.muted, palette.ink, .04)
        : palette.muted;

    return RepaintBoundary(
      key: _homeKey,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text.rich(
                TextSpan(
                  text: profile.name,
                  children: [
                    TextSpan(
                      text: '\n${profile.role}',
                      style: TextStyle(color: roleColor),
                    ),
                  ],
                ),
                style: heading,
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
                  onPressed: () => _scrollTo(_contactKey),
                ),
                PortfolioButton(
                  label: 'View Resume',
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
    final portrait = AspectRatio(
      aspectRatio: 4 / 5,
      child: Image.asset(
        'assets/images/supreeth_profile.jpg',
        fit: BoxFit.cover,
        semanticLabel: 'Portrait of ${profile.name}',
      ),
    );
    final intro = Text(
      'I’m pursuing a BE in Information Science. I’ve mentored students in Flutter and contributed to TechHub and GLUG workshops and ideathons.',
      style: PortfolioTokens.intro(width).copyWith(color: palette.ink),
    );

    return RepaintBoundary(
      key: _aboutKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PortfolioTokens.group,
        children: [
          const SectionHeading('About'),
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
                          header: true,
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
                        header: true,
                        child: Text(item['title']!, style: heading),
                      ),
                      _markdownText(item['body']!, body),
                    ],
                  ),
            ],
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

    return RepaintBoundary(
      key: _experienceKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: PortfolioTokens.group,
        children: [
          const SectionHeading('Experience'),
          for (final experience in experiences)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: PortfolioTokens.related,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(experience.companyName, style: heading),
                      ),
                      Text(
                        experience.role,
                        style: body.copyWith(color: palette.ink),
                      ),
                      if (experience.time.isNotEmpty ||
                          experience.mode.isNotEmpty)
                        Text(
                          [
                            experience.time,
                            experience.mode,
                          ].where((value) => value.isNotEmpty).join(' · '),
                          style: body,
                        ),
                    ],
                  ),
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    role: SemanticsRole.list,
                    child: Column(
                      spacing: PortfolioTokens.tight,
                      children: [
                        for (final point in experience.points)
                          Semantics(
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
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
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

  Widget _skillsGrid(List<String> skills) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final crossAxisCount = constraints.maxWidth > 900
            ? 4
            : constraints.maxWidth > 600
            ? 3
            : 2;
        const spacing = 8.0;
        final tileWidth =
            (constraints.maxWidth - ((crossAxisCount - 1) * spacing)) /
            crossAxisCount;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: skills.map((name) {
            return SizedBox(
              width: tileWidth,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0x557C9CFF)
                              : const Color(0x337C9CFF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: isDark
                              ? const Color(0xFFD8E4FF)
                              : const Color(0xFF49608E),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Future<void> _openProject(BuildContext context, ProjectEntity project) async {
    final parameters = {
      'project_id': project.id,
      'project_title': project.title,
    };
    _analytics.logEvent(name: 'project_expanded', parameters: parameters);

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
        builder: (_) => ProjectDetailsPage(
          project: project,
          onApkDownload: () => _analytics.logEvent(
            name: 'apk_download_clicked',
            parameters: parameters,
          ),
        ),
      ),
    );
  }

  Widget _projectSection() => RepaintBoundary(
    key: _projectsKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionLabel('Portfolio'),
        const SizedBox(height: PortfolioTokens.tight),
        const SectionHeading('Projects'),
        const SizedBox(height: PortfolioTokens.group),
        _projectGrid(),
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
                    onOpen: () => _openProject(context, project),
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
            ? 'Could not load current projects. Showing saved projects.'
            : 'No current projects found. Showing saved projects.';
        final palette = PortfolioPalette.of(context);
        final width = MediaQuery.sizeOf(context).width;
        return Column(
          spacing: PortfolioTokens.related,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: PortfolioTokens.body(width).copyWith(color: palette.body),
            ),
            buildProjectCards(context, _resumeProjects()),
          ],
        );
      },
    );
  }

  List<ProjectEntity> _resumeProjects() {
    return const [
      ProjectEntity(
        id: 'favplaces',
        title: 'FavPlaces - Personal Location Journal',
        subtitle: 'Flutter, SQLite, Google Maps API',
        description:
            'Feature-rich journaling app to catalog places with high-resolution images, custom metadata, and precise GPS coordinates.',
        challenge:
            'Build a location journal that works smoothly with map selection and keeps data reliable offline.',
        solution:
            'Integrated Google Maps for location picking and previews, and used SQLite with Provider for robust local state and storage.',
        impact:
            'Created a dependable offline-first experience for personal place tracking with rich contextual details.',
        techStack: ['Flutter', 'SQLite', 'Google Maps API', 'Provider', 'Dart'],
        videoUrl: '',
        imageUrls: [
          'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=1200&q=80',
        ],
        githubUrl: 'https://github.com/search?q=FavPlaces',
        demoUrl: '',
        apkData: ApkData(
          url: '/downloads/favplaces_v1.0.0_2026-01-05.apk',
          version: '1.0.0',
          size: '24 MB',
          date: '2026-01-05',
        ),
      ),
      ProjectEntity(
        id: 'suraksha-setu',
        title: 'SURAKSHA-SETU - Tourist Safety Monitoring',
        subtitle: 'Flutter, Google Maps API, Blockchain',
        description:
            'Smart India Hackathon 2025 project focused on live tracking, geospatial visualization, and emergency safety workflows.',
        challenge:
            'Enable proactive tourist safety monitoring with real-time alerts while preserving identity trust and low-bandwidth performance.',
        solution:
            'Built geofencing-based safety scoring, multi-channel SOS alerts with live coordinates, and blockchain DID-based verification.',
        impact:
            'Improved incident response and situational awareness in high-risk zones through automated safety intelligence.',
        techStack: ['Flutter', 'Google Maps API', 'Blockchain DID', 'Provider'],
        videoUrl: '',
        imageUrls: [
          'https://images.unsplash.com/photo-1526498460520-4c246339dccb?w=1200&q=80',
        ],
        githubUrl: 'https://github.com/search?q=Tourist',
        demoUrl: '',
      ),
    ];
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, String resumeUrl) {
    final palette = PortfolioPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final compact =
        width < PortfolioTokens.tablet ||
        MediaQuery.textScalerOf(context).scale(14) > 16;
    final items = _navItems();

    return AppBar(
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
                overflow: TextOverflow.ellipsis,
                style: PortfolioTokens.smallHeading(
                  width,
                ).copyWith(fontWeight: FontWeight.w600, color: palette.ink),
              ),
            ),
            Semantics(
              container: true,
              label: 'Main navigation',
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
                      onSelected: (item) => item.onTap(),
                      itemBuilder: (_) => [
                        for (final item in items)
                          PopupMenuItem(
                            value: item,
                            child: Text(
                              item.label,
                              style: TextStyle(color: palette.ink),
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
                            ),
                        child: Text(item.label),
                      ),
                  IconButton(
                    onPressed: () => _toggleTheme(context),
                    tooltip: isDark
                        ? 'Switch to light mode'
                        : 'Switch to dark mode',
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final sectionSpace = PortfolioTokens.sectionSpace(width);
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
      skills: PortfolioPage._defaultSkills,
      aboutItems: PortfolioPage._defaultAboutItems,
      experiences: PortfolioPage._defaultExperiences,
    );

    return FutureBuilder<Map<String, dynamic>?>(
      future: _profileFuture,
      builder: (context, snapshot) {
        final profile = _ProfileContent.fromMap(snapshot.data, fallbackProfile);

        return Scaffold(
          appBar: _buildAppBar(context, profile.resumeUrl),
          backgroundColor: PortfolioPalette.of(context).bg,
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: sectionSpace),
            child: PortfolioWrapper(
              child: Column(
                spacing: sectionSpace,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heroSection(context, profile),
                  _projectSection(),
                  _aboutStory(context, profile),
                  _experienceStory(context, profile.experiences),
                  _sectionContainer(
                    context: context,
                    key: _skillsKey,
                    title: 'Skills',
                    child: _skillsGrid(profile.skills),
                  ),
                  _sectionContainer(
                    context: context,
                    key: _contactKey,
                    title: 'Contact',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.contactIntro,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFD0DCFA)
                                : const Color(0xFF2F3F5E),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            Chip(
                              avatar: const Icon(
                                Icons.email_outlined,
                                size: 16,
                              ),
                              label: Text(profile.email),
                            ),
                            Chip(
                              avatar: const Icon(Icons.call_outlined, size: 16),
                              label: Text(profile.phone),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            OutlinedButton.icon(
                              onPressed: profile.linkedInUrl.isEmpty
                                  ? null
                                  : () => _openExternalUrl(
                                      context,
                                      profile.linkedInUrl,
                                    ),
                              icon: const Icon(Icons.person),
                              label: const Text('LinkedIn'),
                            ),
                            OutlinedButton.icon(
                              onPressed: profile.githubUrl.isEmpty
                                  ? null
                                  : () => _openExternalUrl(
                                      context,
                                      profile.githubUrl,
                                    ),
                              icon: const Icon(Icons.code),
                              label: const Text('GitHub'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Divider(height: 1),
                        const SizedBox(height: 16),
                        ContactForm(submitLeadUseCase: _submitLeadUseCase),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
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
  });

  final String companyName;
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
