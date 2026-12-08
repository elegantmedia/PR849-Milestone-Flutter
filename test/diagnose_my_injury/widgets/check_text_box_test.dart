import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/diagnose_my_injury/widgets/check_text_box.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('CheckTextBox', () {
    testWidgets('shows the label and no tick when unchecked', (tester) async {
      await tester.pumpApp(CheckTextBox(label: 'Sharp', value: false, onChanged: (_) {}));

      expect(find.text('Sharp'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsNothing);
    });

    testWidgets('shows a tick when checked', (tester) async {
      await tester.pumpApp(CheckTextBox(label: 'Sharp', value: true, onChanged: (_) {}));

      expect(find.byIcon(Icons.check), findsOneWidget);
    });

    testWidgets('tapping reports the toggled value', (tester) async {
      bool? result;
      await tester.pumpApp(CheckTextBox(label: 'Sharp', value: false, onChanged: (v) => result = v));
      await tester.tap(find.text('Sharp'));
      await tester.pump();

      expect(result, isTrue);
    });

    testWidgets('tapping a checked box reports false', (tester) async {
      bool? result;
      await tester.pumpApp(CheckTextBox(label: 'Sharp', value: true, onChanged: (v) => result = v));
      await tester.tap(find.text('Sharp'));
      await tester.pump();

      expect(result, isFalse);
    });
  });
}
