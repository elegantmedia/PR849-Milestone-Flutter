import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/diagnose_my_injury/widgets/check_text_box.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_button_box.dart';
import 'package:milestone/phase/view/program_content.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/view/more_details_injury.dart';
import 'package:milestone/programs/view/programs_page.dart';
import 'package:milestone/programs/view/view_programs.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  testWidgets('program details uses the common back button to return to the list', (tester) async {
    await tester.pumpApp(const ProgramsPage());
    await tester.tap(find.text('Hamstring strain Grade 3'));
    await tester.pumpAndSettle();
    expect(find.byType(ViewPrograms), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ViewPrograms), matching: find.byType(CommonAppBar)),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(ViewPrograms), findsNothing);
    expect(find.byType(ProgramsPage), findsOneWidget);
  });

  testWidgets('start opens the form and back returns to the program', (tester) async {
    await tester.pumpApp(
      const ViewPrograms(
        title: 'Example program',
        description: 'Example description',
        image: null,
        duration: '4–10 Weeks',
        structure: '12 Phases',
        phases: [],
      ),
    );
    await tester.tap(find.text('Start Program'));
    await tester.pumpAndSettle();
    expect(find.byType(MoreDetailsInjury), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(MoreDetailsInjury), findsNothing);
    expect(find.text('Example program'), findsOneWidget);
  });

  testWidgets('submit opens the selected program phase overview', (tester) async {
    await tester.pumpApp(const ProgramsPage());
    await tester.enterText(find.byType(TextField), 'plantar');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plantar fascia Tear Rehabilitation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Program'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Submit'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(MoreDetailsInjury),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.byType(ProgramContent), findsOneWidget);
    expect(find.text('Plantar fascia Tear Rehabilitation'), findsOneWidget);
    expect(find.text('40% completed'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(ProgramContent), matching: find.byType(CommonAppBar)),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(MoreDetailsInjury), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty phase overview scrolls on a narrow phone', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpApp(
      const ProgramContent(title: 'Example program', image: null, phases: []),
    );
    await tester.scrollUntilVisible(
      find.text('ALL ASSESSMENTS'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ProgramContent),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('ALL ASSESSMENTS').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('supports selections, pain rating and an unsaved recovery goal', (tester) async {
    await tester.pumpApp(
      const MoreDetailsInjury(
        title: 'Example program',
        image: null,
        phases: [ProgramPhase(title: 'Example phase', subtitle: 'Weeks 1–2')],
      ),
    );

    expect(find.text('Tell us more about the injury'), findsOneWidget);
    await tester.tap(find.text('0–4 days'));
    await tester.pump();
    expect(
      tester
          .widget<RadioButtonBox>(
            find.ancestor(of: find.text('0–4 days'), matching: find.byType(RadioButtonBox)),
          )
          .isSelected,
      isTrue,
    );
    await tester.tap(find.text('5 days to under 2 weeks'));
    await tester.pump();
    expect(
      tester
          .widget<RadioButtonBox>(
            find.ancestor(of: find.text('0–4 days'), matching: find.byType(RadioButtonBox)),
          )
          .isSelected,
      isFalse,
    );
    await tester.ensureVisible(find.text('Fall'));
    await tester.tap(find.text('Fall'));
    await tester.pump();
    expect(
      tester
          .widget<RadioButtonBox>(
            find.ancestor(of: find.text('Fall'), matching: find.byType(RadioButtonBox)),
          )
          .isSelected,
      isTrue,
    );
    await tester.ensureVisible(find.text('Numbness or tingling down your limb'));
    await tester.tap(find.text('Numbness or tingling down your limb'));
    await tester.pump();
    expect(
      tester
          .widget<CheckTextBox>(
            find.ancestor(
              of: find.text('Numbness or tingling down your limb'),
              matching: find.byType(CheckTextBox),
            ),
          )
          .value,
      isTrue,
    );
    await tester.ensureVisible(find.byType(Slider));
    await tester.pumpAndSettle();
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(5);
    await tester.pump();
    expect(find.text('5/10'), findsOneWidget);
    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), 'Return to running');
    await tester.pump();
    expect(find.text('Return to running'), findsOneWidget);
    await tester.ensureVisible(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNotNull);
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.byType(ProgramContent), findsOneWidget);
    expect(find.text('Example program'), findsOneWidget);
    expect(find.text('Example phase'), findsOneWidget);
    expect(find.text('Example progress and assessments only — no program has been started.'), findsOneWidget);
    expect(find.text('40% completed'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(MoreDetailsInjury), findsOneWidget);
    expect(find.text('Return to running'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
