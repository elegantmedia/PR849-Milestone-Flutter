import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/widgets/common_search_bar.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('renders the hint and forwards input and submission', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    String? changed;
    String? submitted;

    await tester.pumpApp(
      CommonSearchBar(
        hintText: 'Search Programs',
        controller: controller,
        onChanged: (value) => changed = value,
        onSubmitted: (value) => submitted = value,
      ),
    );

    expect(find.text('Search Programs'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hamstring');
    expect(controller.text, 'hamstring');
    expect(changed, 'hamstring');

    await tester.testTextInput.receiveAction(TextInputAction.search);
    expect(submitted, 'hamstring');
  });

  testWidgets('disabled search does not accept input', (tester) async {
    await tester.pumpApp(
      const CommonSearchBar(hintText: 'Search', enabled: false),
    );

    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
