import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('new gaps scale and fixed gaps preserve their supplied extent', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Column(
          children: [
            Gaps.gapXs2,
            Gaps.gapSm6,
            Gaps.gapSm10,
            Gaps.gapMd18,
            Gaps.gapLg20,
            Gaps.gapLg22,
            Gaps.gapLg28,
            Gaps.fixed(13),
          ],
        ),
      ),
    );

    final column = tester.widget<Column>(find.byType(Column).last);
    final rendered = column.children.map((child) => tester.getSize(find.byWidget(child)).height).toList();
    expect(
      rendered,
      [AppSpacing.xs2, AppSpacing.sm6, AppSpacing.sm10, AppSpacing.md18, AppSpacing.lg20, AppSpacing.lg22, AppSpacing.lg28, 13],
    );
    expect(tester.takeException(), isNull);
  });
}
