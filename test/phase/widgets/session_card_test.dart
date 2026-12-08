import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/router.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/phase/view/phase_overview.dart';
import 'package:milestone/phase/view/program_content.dart';
import 'package:milestone/phase/view/task_details.dart';
import 'package:milestone/phase/widgets/phase_overview_card.dart';
import 'package:milestone/phase/widgets/session_card.dart';
import 'package:milestone/phase/widgets/session_number_card.dart';
import 'package:milestone/phase/widgets/task_card.dart';
import 'package:milestone/phase/widgets/week_card.dart';
import 'package:milestone/utils/l10n/gen/app_localizations.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

Future<void> pumpWithRouter(WidgetTester tester, Widget home) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => home),
      AppRouter.taskDetailsRoute('/shell'),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) => MaterialApp.router(
        routerConfig: router,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue)),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
}

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('unlocked phase opens its preview, locked phases have no action', (tester) async {
    await tester.pumpApp(
      const ProgramContent(title: 'Example program', image: null, phases: []),
    );
    final cards = tester.widgetList<PhaseOverviewCard>(find.byType(PhaseOverviewCard)).toList();
    expect(cards.where((card) => card.status == PhasePreviewStatus.locked).every((card) => card.onTap == null), isTrue);
    await tester.tap(find.byType(PhaseOverviewCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(PhaseOverview), findsOneWidget);
    expect(find.text('Phase 1'), findsOneWidget);
    expect(
      find.text('Explore example activities for this phase. This is not a treatment plan; selections are not saved.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
  });

  testWidgets('sample progress is independent for variants, weeks and sessions', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpApp(const PhaseOverview(phaseNumber: 1));

    expect(find.byType(WeekCard), findsOneWidget);
    expect(find.byType(SessionNumberCard), findsOneWidget);
    expect(find.text('0/5 activities completed'), findsOneWidget);
    await tester.tap(find.byType(SessionCard).first);
    await tester.pumpAndSettle();
    expect(find.text('1/5 activities completed'), findsOneWidget);

    await tester.tap(find.text('Running Program'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 activities completed'), findsOneWidget);
    expect(find.text('Example running activity 1'), findsOneWidget);
    await tester.tap(find.text('Exercise Program'));
    await tester.pumpAndSettle();
    expect(find.text('1/5 activities completed'), findsOneWidget);

    await tester.tap(find.text('Gym Variant'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 activities completed'), findsOneWidget);
    await tester.tap(find.text('Home Variant'));
    await tester.pumpAndSettle();
    expect(find.text('1/5 activities completed'), findsOneWidget);

    await tester.tap(find.text('Week 2'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 activities completed'), findsOneWidget);
    await tester.tap(find.text('Week 1'));
    await tester.pumpAndSettle();
    expect(find.text('1/5 activities completed'), findsOneWidget);

    await tester.tap(find.text('Session 2'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 activities completed'), findsOneWidget);
    await tester.tap(find.text('Session 1').first);
    await tester.pumpAndSettle();
    expect(find.text('1/5 activities completed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home and gym selector uses a highlighted segment', (tester) async {
    await tester.pumpApp(const PhaseOverview(phaseNumber: 1));
    final homeButton = find.ancestor(of: find.text('Home Variant'), matching: find.byType(TextButton));
    final gymButton = find.ancestor(of: find.text('Gym Variant'), matching: find.byType(TextButton));
    final home = tester.widget<TextButton>(homeButton);
    final gym = tester.widget<TextButton>(gymButton);
    final colors = Theme.of(tester.element(homeButton)).colorScheme;
    expect(home.style!.backgroundColor!.resolve({}), colors.secondary);
    expect(gym.style!.backgroundColor!.resolve({}), Colors.transparent);

    await tester.tap(find.text('Gym Variant'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(homeButton).style!.backgroundColor!.resolve({}), Colors.transparent);
    expect(tester.widget<TextButton>(gymButton).style!.backgroundColor!.resolve({}), colors.secondary);
  });

  testWidgets('exercise and running selector highlights the selected program', (tester) async {
    await tester.pumpApp(const PhaseOverview(phaseNumber: 1));
    final exercise = find.ancestor(of: find.text('Exercise Program'), matching: find.byType(TextButton));
    final running = find.ancestor(of: find.text('Running Program'), matching: find.byType(TextButton));
    final colors = Theme.of(tester.element(exercise)).colorScheme;
    expect(tester.widget<TextButton>(exercise).style!.backgroundColor!.resolve({}), colors.secondary);
    expect(tester.widget<TextButton>(running).style!.backgroundColor!.resolve({}), Colors.transparent);

    await tester.tap(find.text('Running Program'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextButton>(exercise).style!.backgroundColor!.resolve({}), Colors.transparent);
    expect(tester.widget<TextButton>(running).style!.backgroundColor!.resolve({}), colors.secondary);
  });

  testWidgets('gym shows exercise heading and resets running selection', (tester) async {
    await tester.pumpApp(const PhaseOverview(phaseNumber: 1));
    await tester.tap(find.text('Running Program'));
    await tester.pumpAndSettle();
    expect(find.text('Example running activity 1'), findsOneWidget);

    await tester.tap(find.text('Gym Variant'));
    await tester.pumpAndSettle();
    expect(find.text('Exercise Program'), findsOneWidget);
    expect(find.text('Running Program'), findsNothing);
    expect(
      find.ancestor(of: find.text('Exercise Program'), matching: find.byType(TextButton)),
      findsNothing,
    );
    expect(find.text('Towel Scrunch Exercise'), findsOneWidget);

    await tester.tap(find.text('Home Variant'));
    await tester.pumpAndSettle();
    expect(find.text('Running Program'), findsOneWidget);
    expect(find.text('Towel Scrunch Exercise'), findsOneWidget);
  });

  testWidgets('session cards scroll on a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpApp(const PhaseOverview(phaseNumber: 1));
    await tester.scrollUntilVisible(
      find.text('Calf Stretches'),
      200,
      scrollable: find.descendant(of: find.byType(PhaseOverview), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Calf Stretches').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo label reports unavailable without changing completion', (tester) async {
    var changed = false;
    await tester.pumpApp(
      SessionCard(
        title: 'Example exercise',
        details: const ['5 sets'],
        completed: false,
        onChanged: (_) => changed = true,
      ),
    );
    expect(find.text('Demo'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_filled), findsOneWidget);
    await tester.tap(find.text('Demo'));
    await tester.pump();
    expect(find.text('Demo not available'), findsOneWidget);
    expect(changed, isFalse);
  });

  testWidgets('details preview supports tasks and marks only the selected activity', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpWithRouter(tester, const PhaseOverview(phaseNumber: 1));
    await tester.scrollUntilVisible(
      find.text('Towel Scrunch Exercise'),
      200,
      scrollable: find.descendant(of: find.byType(PhaseOverview), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(SessionCard).first, matching: find.text('Demo')));
    await tester.pumpAndSettle();
    expect(find.byType(TaskDetails), findsOneWidget);
    expect(find.text('Example details only, not a treatment plan. Changes are not saved.'), findsOneWidget);
    await tester.tap(find.byTooltip('Demo not available'));
    await tester.pump();
    expect(find.text('Demo not available'), findsOneWidget);
    ScaffoldMessenger.of(tester.element(find.byType(TaskDetails))).hideCurrentSnackBar();
    await tester.scrollUntilVisible(
      find.text('Example task 1'),
      200,
      scrollable: find.descendant(of: find.byType(TaskDetails), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Example task 1'));
    await tester.pumpAndSettle();
    expect(tester.widget<TaskCard>(find.byType(TaskCard).first).completed, isTrue);
    await tester.scrollUntilVisible(
      find.text('Mark as Completed'),
      200,
      scrollable: find.descendant(of: find.byType(TaskDetails), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark as Completed'));
    await tester.pumpAndSettle();
    expect(find.byType(PhaseOverview), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('1/5 activities completed'),
      -200,
      scrollable: find.descendant(of: find.byType(PhaseOverview), matching: find.byType(Scrollable)).first,
    );
    expect(find.text('1/5 activities completed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving details with back does not mark the activity', (tester) async {
    await pumpWithRouter(tester, const PhaseOverview(phaseNumber: 1));
    await tester.tap(find.descendant(of: find.byType(SessionCard).first, matching: find.text('Demo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('0/5 activities completed'), findsOneWidget);
  });

  testWidgets('details route works from phase pushed over program content', (tester) async {
    await pumpWithRouter(tester, const ProgramContent(title: 'Example program', image: null, phases: []));
    await tester.tap(find.byType(PhaseOverviewCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(SessionCard).first, matching: find.text('Demo')));
    await tester.pumpAndSettle();
    expect(find.byType(TaskDetails), findsOneWidget);
    expect(find.text('Towel Scrunch Exercise'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(PhaseOverview), findsOneWidget);
    expect(find.text('0/5 activities completed'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
  });
}
