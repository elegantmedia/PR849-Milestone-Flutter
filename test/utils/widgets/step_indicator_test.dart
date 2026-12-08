import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('StepIndicator', () {
    testWidgets('shows a tick for each completed step only', (tester) async {
      await tester.pumpApp(const StepIndicator(length: 4, currentIndex: 2));

      expect(find.byType(FaIcon), findsNWidgets(2));
    });

    testWidgets('shows no ticks on the first step', (tester) async {
      await tester.pumpApp(const StepIndicator(length: 4, currentIndex: 0));

      expect(find.byType(FaIcon), findsNothing);
    });

    testWidgets('colours completed steps with the primary colour and upcoming steps with the surface', (tester) async {
      await tester.pumpApp(const StepIndicator(length: 4, currentIndex: 1));
      final scheme = Theme.of(tester.element(find.byType(StepIndicator))).colorScheme;

      final decorations = tester
          .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
          .map((c) => (c.decoration! as BoxDecoration).color)
          .toList();

      expect(decorations.first, scheme.primary);
      expect(decorations[1], scheme.surface);
      expect(decorations.last, scheme.surface);
    });

    testWidgets('honours the supplied alignment', (tester) async {
      await tester.pumpApp(
        const StepIndicator(
          length: 4,
          currentIndex: 0,
          mainAxisAlignment: MainAxisAlignment.start,
        ),
      );

      expect(tester.widget<Row>(find.byType(Row).first).mainAxisAlignment, MainAxisAlignment.start);
    });
  });
}
