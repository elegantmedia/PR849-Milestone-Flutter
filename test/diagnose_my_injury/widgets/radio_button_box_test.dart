import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/diagnose_my_injury/widgets/radio_button_box.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('RadioButtonBox', () {
    testWidgets('renders label and optional description', (tester) async {
      await tester.pumpApp(
        RadioButtonBox(label: 'Right', description: 'Right side only', isSelected: false, onTap: () {}),
      );

      expect(find.text('Right'), findsOneWidget);
      expect(find.text('Right side only'), findsOneWidget);
    });

    testWidgets('omits the description when none is given', (tester) async {
      await tester.pumpApp(RadioButtonBox(label: 'Right', isSelected: false, onTap: () {}));

      expect(find.text('Right'), findsOneWidget);
      expect(find.text('Right side only'), findsNothing);
    });

    testWidgets('tapping invokes onTap', (tester) async {
      var taps = 0;
      await tester.pumpApp(RadioButtonBox(label: 'Right', isSelected: true, onTap: () => taps++));
      await tester.tap(find.text('Right'));
      await tester.pump();

      expect(taps, 1);
    });
  });
}
