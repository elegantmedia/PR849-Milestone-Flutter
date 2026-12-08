import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/view/step_5.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_button_box.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('Step5', () {
    testWidgets('renders the function and history questions', (tester) async {
      await tester.pumpApp(Step5(onContinue: () {}));

      expect(find.text('Function & History'), findsOneWidget);
      expect(find.byType(RadioButtonBox), findsWidgets);
    });

    testWidgets('selecting an option updates the selected state', (tester) async {
      await tester.pumpApp(Step5(onContinue: () {}));
      final work = find.widgetWithText(RadioButtonBox, 'Work');
      await tester.ensureVisible(work);
      await tester.tap(work);
      await tester.pump();

      expect(tester.widget<RadioButtonBox>(work).isSelected, isTrue);
    });

    testWidgets('accepts free text answers', (tester) async {
      await tester.pumpApp(Step5(onContinue: () {}));
      await tester.enterText(find.byType(EditableText).first, 'Run a marathon');

      expect(find.text('Run a marathon'), findsOneWidget);
    });

    testWidgets('continue invokes onContinue', (tester) async {
      var continued = false;
      await tester.pumpApp(Step5(onContinue: () => continued = true));
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(continued, isTrue);
    });
  });
}
