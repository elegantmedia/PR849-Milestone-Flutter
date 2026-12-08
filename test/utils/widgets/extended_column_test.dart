import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/widgets/extended_column.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('ExtendedColumn', () {
    testWidgets('renders all children', (tester) async {
      await tester.pumpApp(const ExtendedColumn(children: [Text('One'), Text('Two')]));

      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsOneWidget);
    });

    testWidgets('applies the default horizontal padding', (tester) async {
      await tester.pumpApp(const ExtendedColumn(children: [Text('One')]));

      final padding = tester.widget<Padding>(find.ancestor(of: find.byType(Column), matching: find.byType(Padding)).first);
      expect(padding.padding, const EdgeInsets.symmetric(horizontal: 16));
    });

    testWidgets('fills the available height so spaced children can pin to the bottom', (tester) async {
      await tester.pumpApp(
        const ExtendedColumn(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text('Top'), Text('Bottom')],
        ),
      );

      final bottom = tester.getBottomLeft(find.text('Bottom')).dy;
      expect(bottom, greaterThan(tester.getSize(find.byType(ExtendedColumn)).height - 40));
    });

    testWidgets('scrolls when content exceeds the available height', (tester) async {
      await tester.pumpApp(
        ExtendedColumn(children: [for (var i = 0; i < 40; i++) Text('Row $i')]),
      );
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -2000));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('Row 39'), findsOneWidget);
    });
  });
}
