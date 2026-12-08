import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/view/step_2.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('Step2', () {
    testWidgets('continue reports blank answers with the default side', (tester) async {
      Map<String, String>? injury;
      Map<String, String>? activity;
      var continued = false;
      await tester.pumpApp(
        Step2(
          onContinue: () => continued = true,
          onReviewAnswers: (i, a) {
            injury = i;
            activity = a;
          },
        ),
      );
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(continued, isTrue);
      expect(injury!.values, contains('Left'));
      expect(injury!.values.where((v) => v.isEmpty), isNotEmpty);
      expect(activity!.values.every((v) => v.isEmpty), isTrue);
    });

    testWidgets('selecting a side and entering an activity are reported trimmed', (tester) async {
      Map<String, String>? injury;
      Map<String, String>? activity;
      await tester.pumpApp(
        Step2(
          onContinue: () {},
          onReviewAnswers: (i, a) {
            injury = i;
            activity = a;
          },
        ),
      );
      await tester.ensureVisible(find.text('Right'));
      await tester.tap(find.text('Right'));
      await tester.pump();
      await tester.enterText(find.byType(EditableText).at(1), '  Running  ');
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(injury!.values, contains('Right'));
      expect(activity!.values, contains('Running'));
    });

    testWidgets('continue works without an onReviewAnswers callback', (tester) async {
      var continued = false;
      await tester.pumpApp(Step2(onContinue: () => continued = true));
      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(continued, isTrue);
    });
  });
}
