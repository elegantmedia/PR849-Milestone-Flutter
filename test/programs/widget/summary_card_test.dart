import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/programs/widget/summary_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('summary card renders its label and value', (tester) async {
    await tester.pumpApp(const SummaryCard(label: 'DURATION', value: '4–10 Weeks'));

    expect(find.text('DURATION'), findsOneWidget);
    expect(find.text('4–10 Weeks'), findsOneWidget);
  });
}
