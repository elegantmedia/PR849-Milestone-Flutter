import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/programs/model/program_phase.dart';
import 'package:milestone/programs/widget/phase_card.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('phase card renders the supplied phase and number', (tester) async {
    await tester.pumpApp(
      const PhaseCard(
        number: 2,
        phase: ProgramPhase(title: 'Example phase', subtitle: 'Weeks 3–6'),
      ),
    );

    expect(find.text('2'), findsOneWidget);
    expect(find.text('Example phase'), findsOneWidget);
    expect(find.text('Weeks 3–6'), findsOneWidget);
  });
}
