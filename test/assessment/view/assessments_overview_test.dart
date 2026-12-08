import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/router.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/assessment/view/all_assessment_overview.dart';
import 'package:milestone/assessment/view/assessment_history.dart';
import 'package:milestone/assessment/view/assessments_overview.dart';
import 'package:milestone/assessment/view/task_of_assessment.dart';
import 'package:milestone/assessment/widgets/all_assessment_card.dart';
import 'package:milestone/assessment/widgets/assessment_card.dart';
import 'package:milestone/assessment/widgets/assessment_history_card.dart';
import 'package:milestone/phase/view/program_content.dart';
import 'package:milestone/utils/l10n/gen/app_localizations.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

Future<void> pumpAssessmentRouter(WidgetTester tester, {Widget? home}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => home ?? const ProgramContent(title: 'Example program', image: null, phases: []),
      ),
      ...AppRouter.assessmentRoutes('/shell'),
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
  setUp(() => GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider()));
  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('assessment actions stay side by side with single-line labels', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpApp(
      Padding(
        padding: const EdgeInsets.all(18),
        child: AllAssessmentCard(
          title: 'Example',
          description: 'Description',
          onTakeAssessment: () {},
          onHistory: () {},
        ),
      ),
    );
    final take = tester.getRect(find.byType(ElevatedButton));
    final history = tester.getRect(find.byType(OutlinedButton));
    expect(take.top, history.top);
    expect(take.right, lessThan(history.left));
    expect(tester.widget<Text>(find.text('Take Assessment')).maxLines, 1);
    expect(tester.widget<Text>(find.text('History')).maxLines, 1);
    expect(find.text('Take Assessment').hitTestable(), findsOneWidget);
    expect(find.text('History').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('assessment card invokes separate callbacks and supports disabled actions', (tester) async {
    var takeCalls = 0;
    var historyCalls = 0;
    await tester.pumpApp(
      AllAssessmentCard(
        title: 'Example',
        description: 'Description',
        onTakeAssessment: () => takeCalls++,
        onHistory: () => historyCalls++,
      ),
    );
    await tester.tap(find.text('Take Assessment'));
    await tester.tap(find.text('History'));
    expect(takeCalls, 1);
    expect(historyCalls, 1);

    await tester.pumpApp(
      const AssessmentCard(title: 'Example', description: 'Description', onTakeAssessment: null),
    );
    expect(find.text('History'), findsNothing);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);
  });

  testWidgets('milestone preview shows example progress and unavailable actions', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAssessmentRouter(tester);
    await tester.scrollUntilVisible(
      find.text('Milestone 1 Assessment'),
      200,
      scrollable: find.descendant(of: find.byType(ProgramContent), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Milestone 1 Assessment'));
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentsOverview), findsOneWidget);
    expect(find.byType(AllAssessmentOverview), findsNothing);
    expect(tester.widget<AssessmentsOverview>(find.byType(AssessmentsOverview)).milestoneNumber, 1);
    expect(find.text('Example progress: 1 / 4'), findsOneWidget);
    expect(find.text('Example assessments only. No results are recorded.'), findsOneWidget);
    expect(find.byType(AssessmentCard), findsWidgets);
    expect(find.byType(AllAssessmentCard), findsNothing);
    expect(find.text('History'), findsNothing);
    await tester.tap(find.text('Take Assessment').first);
    await tester.pumpAndSettle();
    expect(find.byType(TaskOfAssessment), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Example progress: 1 / 4'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Submit'),
      200,
      scrollable: find.descendant(of: find.byType(AssessmentsOverview), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pump();
    expect(find.text('Assessments and history are not yet available.'), findsOneWidget);
    expect(find.byType(AssessmentsOverview), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all assessments preview shows history and reports actions unavailable', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpAssessmentRouter(tester);
    await tester.scrollUntilVisible(
      find.text('ALL ASSESSMENTS'),
      200,
      scrollable: find.descendant(of: find.byType(ProgramContent), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ALL ASSESSMENTS'));
    await tester.pumpAndSettle();
    expect(find.byType(AllAssessmentOverview), findsOneWidget);
    expect(find.byType(AssessmentsOverview), findsNothing);
    expect(find.text('All Assessments'), findsOneWidget);
    expect(find.byType(AllAssessmentCard), findsWidgets);
    expect(find.byType(AssessmentCard), findsNothing);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Submit'), findsNothing);
    await tester.tap(find.text('History').first);
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentHistory), findsOneWidget);
    expect(find.text('No pain ratings recorded yet.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(AllAssessmentOverview), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preview returns to program content opened on the navigator', (tester) async {
    await pumpAssessmentRouter(
      tester,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (context) => const ProgramContent(title: 'Example program', image: null, phases: []),
              ),
            ),
            child: const Text('Open program'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open program'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Milestone 2 Assessment'),
      200,
      scrollable: find.descendant(of: find.byType(ProgramContent), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Milestone 2 Assessment'));
    await tester.pumpAndSettle();
    expect(find.text('Milestone 2 Assessment'), findsOneWidget);
    expect(find.byType(AssessmentsOverview), findsOneWidget);
    expect(tester.widget<AssessmentsOverview>(find.byType(AssessmentsOverview)).milestoneNumber, 2);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
  });

  testWidgets('history route displays supplied ratings and results', (tester) async {
    await pumpAssessmentRouter(
      tester,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Pages.assessmentHistory.push<void>(
              context,
              extra: const [
                AssessmentHistoryEntry(title: 'Example first steps', rating: 5, maximum: 5, passed: true),
                AssessmentHistoryEntry(title: 'Example first steps', rating: 1, maximum: 5, passed: false),
              ],
            ),
            child: const Text('Open history'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open history'));
    await tester.pumpAndSettle();
    expect(find.byType(AssessmentHistoryCard), findsNWidgets(2));
    expect(find.text('5/5'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Pass'), findsOneWidget);
    expect(find.text('Not Passed'), findsOneWidget);
    expect(find.text('No pain ratings recorded yet.'), findsNothing);
    final indicators = tester.widgetList<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).toList();
    expect(indicators[0].value, 1);
    expect(indicators[1].value, 0.2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('assessment task preview slider does not generate clinical results', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpApp(const TaskOfAssessment(title: 'Example assessment'));
    await tester.scrollUntilVisible(
      find.byType(Slider),
      200,
      scrollable: find.descendant(of: find.byType(TaskOfAssessment), matching: find.byType(Scrollable)).first,
    );
    tester.widget<Slider>(find.byType(Slider)).onChanged!(10);
    await tester.pumpAndSettle();
    expect(find.text('10/10'), findsOneWidget);
    expect(find.text('Example: Pass'), findsNothing);
    expect(find.text('Example: Not Passed'), findsNothing);
    expect(find.text('Next').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('assessment task supports explicit example result states', (tester) async {
    for (final result in [AssessmentPreviewResult.passed, AssessmentPreviewResult.notPassed]) {
      await tester.pumpApp(TaskOfAssessment(title: 'Example assessment', result: result));
      await tester.scrollUntilVisible(
        find.text(result == AssessmentPreviewResult.passed ? 'Example: Pass' : 'Example: Not Passed'),
        200,
        scrollable: find.descendant(of: find.byType(TaskOfAssessment), matching: find.byType(Scrollable)).first,
      );
      await tester.pumpAndSettle();
      if (result == AssessmentPreviewResult.notPassed) {
        expect(find.text('Example warning only — this is not a clinical assessment result.'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
