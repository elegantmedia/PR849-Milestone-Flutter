import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/programs/view/programs_page.dart';
import 'package:milestone/programs/view/view_programs.dart';
import 'package:milestone/programs/widget/programs_card.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('shows the example programs and their available details', (tester) async {
    await tester.pumpApp(const ProgramsPage());

    expect(find.text('Programs'), findsOneWidget);
    expect(find.byType(ProgramsCard), findsNWidgets(2));
    expect(find.text('Hamstring strain Grade 3'), findsOneWidget);
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsOneWidget);
    expect(find.text('4–10 Weeks'), findsNWidgets(2));
    expect(find.text('12 Phases'), findsNWidgets(2));
    final cards = tester.widgetList<ProgramsCard>(find.byType(ProgramsCard)).toList();
    expect(cards[0].image, const AssetImage(AppImages.image1));
    expect(cards[1].image, const AssetImage(AppImages.image2));
  });

  testWidgets('combines category and case-insensitive search filters', (tester) async {
    await tester.pumpApp(const ProgramsPage());

    await tester.tap(find.text('Thigh'));
    await tester.pumpAndSettle();
    expect(find.text('Hamstring strain Grade 3'), findsOneWidget);
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsNothing);

    await tester.enterText(find.byType(TextField), 'PLANTAR');
    await tester.pumpAndSettle();
    expect(find.text('No programs found'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsOneWidget);
    expect(find.text('Hamstring strain Grade 3'), findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.byType(ProgramsCard), findsNWidgets(2));
  });

  testWidgets('fits and scrolls on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(const ProgramsPage());
    final titlePosition = tester.getTopLeft(find.text('Programs'));
    final categoryPosition = tester.getTopLeft(find.text('Thigh'));
    final searchPosition = tester.getTopLeft(find.byType(CommonSearchBar));
    final firstCardPosition = tester.getTopLeft(find.byType(ProgramsCard).first);
    await tester.scrollUntilVisible(
      find.text('Plantar fascia Tear Rehabilitation'),
      200,
      scrollable: find.byWidgetPredicate(
        (widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plantar fascia Tear Rehabilitation').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('Programs')), titlePosition);
    expect(tester.getTopLeft(find.text('Thigh')), categoryPosition);
    expect(tester.getTopLeft(find.byType(CommonSearchBar)), searchPosition);
    expect(tester.getTopLeft(find.byType(ProgramsCard).first).dy, lessThan(firstCardPosition.dy));
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the selected program and returns to the filtered list', (tester) async {
    await tester.pumpApp(const ProgramsPage());
    await tester.enterText(find.byType(TextField), 'plantar');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProgramsCard));
    await tester.pumpAndSettle();

    expect(find.byType(ViewPrograms), findsOneWidget);
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsOneWidget);
    expect(find.text('4–10 Weeks'), findsOneWidget);
    expect(find.text('12 Phases'), findsOneWidget);
    expect(find.text('Example phases'), findsOneWidget);
    expect(find.text('Deload and Tissue Healing'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNotNull);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ViewPrograms), findsNothing);
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsOneWidget);
    expect(find.text('Hamstring strain Grade 3'), findsNothing);
  });

  testWidgets('displays unavailable phase details for the other program', (tester) async {
    await tester.pumpApp(const ProgramsPage());
    await tester.tap(find.byType(ProgramsCard).first);
    await tester.pumpAndSettle();

    expect(find.text('Hamstring strain Grade 3'), findsOneWidget);
    expect(find.text('Phase details are not yet available.'), findsOneWidget);
    expect(find.text('Deload and Tissue Healing'), findsNothing);
  });

  testWidgets('detail content scrolls on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(const ProgramsPage());
    await tester.enterText(find.byType(TextField), 'plantar');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ProgramsCard));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Deloading Phase'),
      200,
      scrollable: find.descendant(
        of: find.byType(ViewPrograms),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Deloading Phase').hitTestable(), findsOneWidget);
    expect(find.text('Start Program').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
