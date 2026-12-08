import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/view/step_1.dart';
import 'package:milestone/diagnose_my_injury/widgets/check_text_box.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('Step1', () {
    testWidgets('renders the pain rating intro and safety checks', (tester) async {
      await tester.pumpApp(Step1(onContinue: () {}));

      expect(find.byType(CheckTextBox), findsWidgets);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('tapping a safety check toggles it', (tester) async {
      await tester.pumpApp(Step1(onContinue: () {}));
      final first = find.byType(CheckTextBox).first;

      expect(tester.widget<CheckTextBox>(first).value, isFalse);
      await tester.tap(first);
      await tester.pump();
      expect(tester.widget<CheckTextBox>(find.byType(CheckTextBox).first).value, isTrue);

      await tester.tap(find.byType(CheckTextBox).first);
      await tester.pump();
      expect(tester.widget<CheckTextBox>(find.byType(CheckTextBox).first).value, isFalse);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('continue invokes onContinue', (tester) async {
      var continued = false;
      await tester.pumpApp(Step1(onContinue: () => continued = true));
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(continued, isTrue);
    });
  });
}
