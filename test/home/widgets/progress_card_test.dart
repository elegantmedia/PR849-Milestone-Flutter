import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/home/widgets/progress_card.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

ProgressCard _card({required bool active}) => ProgressCard(
      hasActiveProgram: active,
      title: 'Active Program',
      injury: 'Hamstring Strain',
      progressLabel: '40%',
      phase: 'Phase 2 of 5',
      nextSession: 'Start next session',
    );

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  group('ProgressCard', () {
    testWidgets('shows the empty state when there is no active program', (tester) async {
      await tester.pumpApp(SingleChildScrollView(child: _card(active: false)));

      expect(find.text('No Active Programs'), findsOneWidget);
      expect(find.text('Start a rehabilitation program to begin tracking your progress'), findsOneWidget);
      expect(find.text('Diagnose My Injury'), findsOneWidget);
      expect(find.text('Hamstring Strain'), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('shows the program details when active', (tester) async {
      await tester.pumpApp(SingleChildScrollView(child: _card(active: true)));

      expect(find.text('Active Program'), findsOneWidget);
      expect(find.text('Hamstring Strain'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('Phase 2 of 5'), findsOneWidget);
      expect(find.text('Start next session'), findsOneWidget);
      expect(find.text('No Active Programs'), findsNothing);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.4);
    });
  });
}
