import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/phase/view/program_content.dart';
import 'package:milestone/phase/widgets/phase_overview_card.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('shows example statuses, blurred locked cards and assessments', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(
      const ProgramContent(
        title: 'Example program',
        image: AssetImage(AppImages.image1),
        phases: [],
      ),
    );
    expect(find.text('Example progress and assessments only — no program has been started.'), findsOneWidget);
    expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.4);
    expect(find.text('40% completed'), findsOneWidget);
    final titlePosition = tester.getTopLeft(find.text('Example program'));
    final progressPosition = tester.getTopLeft(find.byType(LinearProgressIndicator));
    final listScroll = find.descendant(of: find.byType(ProgramContent), matching: find.byType(Scrollable)).first;
    final initialOffset = tester.state<ScrollableState>(listScroll).position.pixels;

    await tester.scrollUntilVisible(
      find.text('ALL ASSESSMENTS'),
      200,
      scrollable: listScroll,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Example program')), titlePosition);
    expect(tester.getTopLeft(find.byType(LinearProgressIndicator)), progressPosition);
    expect(tester.state<ScrollableState>(listScroll).position.pixels, greaterThan(initialOffset));
    expect(find.byTooltip('Back').hitTestable(), findsOneWidget);
    expect(find.text('ALL ASSESSMENTS').hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Milestone 2 Assessment'),
      -100,
      scrollable: find.descendant(of: find.byType(ProgramContent), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Milestone 2 Assessment'), findsOneWidget);
    final lockedCards = tester.widgetList<PhaseOverviewCard>(find.byType(PhaseOverviewCard)).where((card) => card.status == PhasePreviewStatus.locked).toList();
    expect(lockedCards, isNotEmpty);
    expect(find.descendant(of: find.byWidget(lockedCards.first), matching: find.byType(ImageFiltered)), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
