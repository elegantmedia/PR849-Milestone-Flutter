import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_button_box.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_group.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('DiagnosisRadioGroup', () {
    testWidgets('renders one box per option with descriptions', (tester) async {
      await tester.pumpApp(
        DiagnosisRadioGroup(options: testDiagnosisOptions, selectedValue: null, onSelected: (_) {}),
      );

      expect(find.byType(RadioButtonBox), findsNWidgets(testDiagnosisOptions.length));
      expect(find.text('Left'), findsOneWidget);
      expect(find.text('Right side only'), findsOneWidget);
    });

    testWidgets('marks only the matching option as selected', (tester) async {
      await tester.pumpApp(
        DiagnosisRadioGroup(options: testDiagnosisOptions, selectedValue: 'right', onSelected: (_) {}),
      );

      final selected = tester
          .widgetList<RadioButtonBox>(find.byType(RadioButtonBox))
          .where((box) => box.isSelected)
          .map((box) => box.label);

      expect(selected, ['Right']);
    });

    testWidgets('tapping an option reports its value', (tester) async {
      String? selected;
      await tester.pumpApp(
        DiagnosisRadioGroup(options: testDiagnosisOptions, selectedValue: null, onSelected: (v) => selected = v),
      );
      await tester.tap(find.text('Both'));
      await tester.pump();

      expect(selected, 'both');
    });
  });
}
