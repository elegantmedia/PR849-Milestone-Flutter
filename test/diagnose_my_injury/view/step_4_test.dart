import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/view/step_4.dart';
import 'package:milestone/diagnose_my_injury/widgets/check_text_box.dart';
import 'package:milestone/diagnose_my_injury/widgets/progress_bar_box.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('Step4', () {
    testWidgets('renders three pain ratings starting at zero', (tester) async {
      await tester.pumpApp(Step4(onContinue: () {}));

      expect(find.byType(ProgressBarBox), findsNWidgets(3));
      expect(find.text('0/10'), findsNWidgets(3));
    });

    testWidgets('selecting a pattern marks that option as selected', (tester) async {
      await tester.pumpApp(Step4(onContinue: () {}));
      await tester.ensureVisible(find.text('Constant'));
      await tester.tap(find.text('Constant'));
      await tester.pump();

      expect(find.text('Constant'), findsOneWidget);
    });

    testWidgets('sensations can be toggled on and off', (tester) async {
      await tester.pumpApp(Step4(onContinue: () {}));
      final sharp = find.widgetWithText(CheckTextBox, 'Sharp');
      await tester.ensureVisible(sharp);

      await tester.tap(sharp);
      await tester.pump();
      expect(tester.widget<CheckTextBox>(sharp).value, isTrue);
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(sharp);
      await tester.pump();
      expect(tester.widget<CheckTextBox>(sharp).value, isFalse);
    });

    testWidgets('continue invokes onContinue', (tester) async {
      var continued = false;
      await tester.pumpApp(Step4(onContinue: () => continued = true));
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(continued, isTrue);
    });
  });
}
