import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/assets/spacing.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('scaled spacing keeps the design ordering', (tester) async {
    await tester.pumpApp(const SizedBox());

    final values = [
      AppSpacing.xs2,
      AppSpacing.xs4,
      AppSpacing.sm6,
      AppSpacing.sm8,
      AppSpacing.sm10,
      AppSpacing.md12,
      AppSpacing.md14,
      AppSpacing.md16,
      AppSpacing.md18,
      AppSpacing.lg20,
      AppSpacing.lg22,
      AppSpacing.lg24,
      AppSpacing.lg28,
      AppSpacing.xl32,
      AppSpacing.xl40,
      AppSpacing.xxl48,
    ];

    expect(values.every((v) => v > 0), isTrue);
    expect(values, orderedEquals([...values]..sort()));
  });

  testWidgets('edge inset helpers are symmetric on the expected axis', (tester) async {
    await tester.pumpApp(const SizedBox());

    expect(AppSpacing.horizontalMd16.vertical, 0);
    expect(AppSpacing.horizontalMd16.left, AppSpacing.horizontalMd16.right);
    expect(AppSpacing.verticalMd16.horizontal, 0);
    expect(AppSpacing.verticalMd16.top, AppSpacing.verticalMd16.bottom);
    expect(AppSpacing.allMd16.left, AppSpacing.allMd16.top);
    expect(AppSpacing.zero, EdgeInsets.zero);
  });
}
