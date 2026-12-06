import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/core/di/service_locator.dart';
import 'package:portfolio_website/core/theme/app_theme.dart';
import 'package:portfolio_website/domain/entities/lead_message.dart';
import 'package:portfolio_website/domain/entities/project_entity.dart';
import 'package:portfolio_website/domain/repositories/project_repository.dart';
import 'package:portfolio_website/domain/usecases/get_profile_use_case.dart';
import 'package:portfolio_website/domain/usecases/get_projects_use_case.dart';
import 'package:portfolio_website/domain/usecases/submit_lead_use_case.dart';
import 'package:portfolio_website/presentation/bloc/project_bloc.dart';
import 'package:portfolio_website/presentation/bloc/project_state.dart';
import 'package:portfolio_website/presentation/pages/portfolio_page.dart';
import 'package:portfolio_website/presentation/pages/project_details_page.dart';
import 'package:portfolio_website/presentation/widgets/company_logo.dart';
import 'package:portfolio_website/presentation/widgets/hero_collage.dart';
import 'package:portfolio_website/presentation/widgets/phone_frame.dart';
import 'package:portfolio_website/presentation/widgets/portfolio_design.dart';
import 'package:portfolio_website/presentation/widgets/section_reveal.dart';
import 'package:visibility_detector/visibility_detector.dart';

class _Analytics extends Fake implements FirebaseAnalytics {
  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
    List<AnalyticsEventItem>? items,
    AnalyticsCallOptions? callOptions,
  }) async {}
}

class _Repository implements ProjectRepository {
  LeadMessage? submitted;

  @override
  Future<List<ProjectEntity>> getProjects() async => [];

  @override
  Future<Map<String, dynamic>?> getProfile() async => null;

  @override
  Future<void> submitLead(LeadMessage lead) async {
    submitted = lead;
  }
}

class _ProjectFixture extends ProjectBloc {
  _ProjectFixture(_Repository repository, FirebaseAnalytics analytics)
    : super(
        getProjectsUseCase: GetProjectsUseCase(repository),
        analytics: analytics,
      ) {
    emit(
      const ProjectLoaded([
        ProjectEntity(
          id: 'fixture',
          title: 'Project management system',
          subtitle: '',
          description: '',
          challenge: '',
          solution: '',
          impact: '',
          techStack: ['Flutter'],
          videoUrl: '',
          imageUrls: [],
          githubUrl: '',
          demoUrl: '',
        ),
      ]),
    );
  }
}

Future<_Repository> _pumpPortfolio(
  WidgetTester tester,
  double width, {
  bool dark = false,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final repository = _Repository();
  final analytics = _Analytics();
  getIt.registerSingleton<FirebaseAnalytics>(analytics);
  getIt.registerSingleton(GetProfileUseCase(repository));
  getIt.registerSingleton(SubmitLeadUseCase(repository));
  addTearDown(getIt.reset);

  await tester.pumpWidget(
    BlocProvider<ProjectBloc>(
      create: (_) => _ProjectFixture(repository, analytics),
      child: MaterialApp(
        theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const PortfolioPage(),
        onGenerateRoute: projectDetailsRoute,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  final visibility = VisibilityDetectorController.instance;
  final originalInterval = visibility.updateInterval;

  setUp(() => visibility.updateInterval = Duration.zero);
  tearDown(() => visibility.updateInterval = originalInterval);

  const widths = [
    390.0,
    600.0,
    809.0,
    810.0,
    999.0,
    1000.0,
    1024.0,
    1119.0,
    1120.0,
    1199.0,
    1200.0,
    1440.0,
  ];
  for (final (width, dark) in [
    for (final width in widths) (width, false),
    for (final width in [390.0, 810.0, 1200.0]) (width, true),
  ]) {
    final theme = dark ? 'dark' : 'light';
    testWidgets('Portfolio fits at ${width.toInt()} px ($theme)', (
      tester,
    ) async {
      await _pumpPortfolio(tester, width, dark: dark);

      final wordmark = find.text('Supreeth Raj');
      expect(
        tester.renderObject<RenderParagraph>(wordmark).didExceedMaxLines,
        isFalse,
      );
      expect(
        tester.getRect(find.text('Resume').first).right,
        lessThanOrEqualTo(width),
      );
      expect(
        find.byTooltip('Open navigation menu'),
        width < 1120 ? findsOneWidget : findsNothing,
      );

      final viewport = tester.state<ScrollableState>(
        find.byType(Scrollable).first,
      );
      for (final heading in [
        'Projects',
        'About',
        'Experience',
        'Skills',
        'Get in touch',
      ]) {
        final section = find.text(heading).last;
        await tester.ensureVisible(section);
        await tester.pumpAndSettle();
        expect(tester.getRect(section).left, greaterThanOrEqualTo(0));
        expect(tester.getRect(section).right, lessThanOrEqualTo(width));
      }
      final logo = tester.getRect(find.byType(CompanyLogo));
      final company = tester.getRect(find.text('WhiterApps'));
      final dates = tester.getRect(find.textContaining('Jul 2026'));
      expect(logo.width, closeTo(logo.height, 0.01));
      expect(logo.top, closeTo(company.top, 0.01));
      expect(logo.bottom, closeTo(dates.bottom, 0.01));

      final collage = tester.getRect(find.byType(HeroCollage));
      final screens = [
        for (var index = 0; index < 3; index++)
          tester.getRect(find.byType(PhoneFrame).at(index)),
      ];
      expect(screens[1].width, greaterThan(screens[0].width));
      expect(screens[1].top, lessThan(screens[0].top));
      expect(screens[1].top, lessThan(screens[2].top));
      for (final screen in screens) {
        expect(screen.left, greaterThanOrEqualTo(collage.left - 0.01));
        expect(screen.right, lessThanOrEqualTo(collage.right + 0.01));
        expect(screen.top, greaterThanOrEqualTo(collage.top - 0.01));
        expect(screen.bottom, lessThanOrEqualTo(collage.bottom + 0.01));
        expect(screen.bottom, closeTo(screens[1].bottom, 0.01));
        expect(screen.height / screen.width, closeTo(19 / 9, 0.01));
      }
      expect(viewport.position.axis, Axis.vertical);
      expect(tester.takeException(), isNull);
    });
  }

  test('Company logo lookup normalizes the company name', () {
    for (final name in ['Dotsin', 'DotsIn', 'Dots In']) {
      expect(companyLogoAsset(name), 'assets/images/companies/dotsin.png');
    }
    expect(
      companyLogoAsset('WhiterApps'),
      'assets/images/companies/whiterapps.png',
    );
    expect(
      companyLogoAsset('Test Corp.'),
      'assets/images/companies/testcorp.png',
    );
  });

  testWidgets('Project card exposes its own named link', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await _pumpPortfolio(tester, 1200);
      final link = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Project management system',
      );
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();

      final node = tester.getSemantics(link);
      expect(node.flagsCollection.isLink, isTrue);
      expect(node.label, contains('Project management system'));
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(projectDetailsUri('fixture').toString());
      await tester.pumpAndSettle();
      expect(find.byType(ProjectDetailsPage), findsOneWidget);
      expect(find.text('Back to Projects'), findsOneWidget);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('Contact rejects empty input and submits valid fields', (
    tester,
  ) async {
    final repository = await _pumpPortfolio(tester, 390);
    final send = find.text('Send Message');
    await tester.pumpAndSettle();
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name'), findsOneWidget);
    expect(repository.submitted, isNull);

    final fields = find.byType(TextFormField);
    for (final (index, value) in [
      (0, 'Portfolio tester'),
      (1, 'tester@example.com'),
      (2, 'Checking the portfolio contact form.'),
    ]) {
      await tester.ensureVisible(fields.at(index));
      await tester.enterText(fields.at(index), value);
    }
    await tester.pumpAndSettle();
    await tester.ensureVisible(send);
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repository.submitted?.email, 'tester@example.com');
    expect(find.text('Message sent. Thanks for reaching out.'), findsOneWidget);
  });

  for (final reduceMotion in [false, true]) {
    testWidgets(
      'Section reveal keeps content visible (reduced: $reduceMotion)',
      (tester) async {
        const target = Key('reveal target');
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(disableAnimations: reduceMotion),
              child: child!,
            ),
            home: const Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 1000),
                    SectionReveal(child: Text('Visible content', key: target)),
                    SizedBox(height: 1000),
                  ],
                ),
              ),
            ),
          ),
        );
        final reveal = find.descendant(
          of: find.byType(SectionReveal),
          matching: find.byType(Opacity),
        );
        double opacity() => tester.widget<Opacity>(reveal).opacity;
        expect(opacity(), 1);
        await tester.ensureVisible(find.byKey(target));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        if (reduceMotion) {
          expect(opacity(), 1);
        } else {
          expect(opacity(), allOf(greaterThan(0.85), lessThan(1)));
        }
        await tester.pumpAndSettle();
        expect(opacity(), 1);

        final viewport = tester.state<ScrollableState>(
          find.byType(Scrollable).first,
        );
        viewport.position.jumpTo(0);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(target));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(opacity(), 1);
      },
    );
  }
  testWidgets('Pill buttons suppress their transition in reduced motion', (
    tester,
  ) async {
    for (final (reduceMotion, duration) in [
      (false, const Duration(milliseconds: 400)),
      (true, Duration.zero),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(disableAnimations: reduceMotion),
            child: child!,
          ),
          home: const Scaffold(
            body: PortfolioButton(label: 'Disabled', onPressed: null),
          ),
        ),
      );
      final button = tester.widget<TextButton>(find.byType(TextButton));
      final slide = tester.widget<AnimatedSlide>(find.byType(AnimatedSlide));
      expect(button.onPressed, isNull);
      expect(button.style?.animationDuration, duration);
      expect(slide.duration, duration);
      expect(slide.offset, Offset.zero);
    }
  });
}
