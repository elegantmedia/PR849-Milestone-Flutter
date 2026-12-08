import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/widgets/question_feild.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_group.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('QuestionField', () {
    testWidgets('renders the title and optional description', (tester) async {
      await tester.pumpApp(const QuestionField(title: 'Which side?', description: 'Pick one'));

      expect(find.text('Which side?'), findsOneWidget);
      expect(find.text('Pick one'), findsOneWidget);
      expect(find.byType(DiagnosisRadioGroup), findsNothing);
    });

    testWidgets('renders radio options and reports selection', (tester) async {
      String? selected;
      await tester.pumpApp(
        QuestionField(
          title: 'Which side?',
          options: testDiagnosisOptions,
          selectedValue: 'left',
          onSelected: (v) => selected = v,
        ),
      );
      await tester.tap(find.text('Both'));
      await tester.pump();

      expect(find.byType(DiagnosisRadioGroup), findsOneWidget);
      expect(selected, 'both');
    });

    testWidgets('does not render options without an onSelected callback', (tester) async {
      await tester.pumpApp(const QuestionField(title: 'Which side?', options: testDiagnosisOptions));

      expect(find.byType(DiagnosisRadioGroup), findsNothing);
    });

    testWidgets('renders a custom child', (tester) async {
      await tester.pumpApp(const QuestionField(title: 'Q', child: Text('custom child')));

      expect(find.text('custom child'), findsOneWidget);
    });
  });
}
