import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/utils/assets/radius.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('scaled radii keep the design ordering', (tester) async {
    await tester.pumpApp(const SizedBox());

    final values = [AppRadius.xs4, AppRadius.sm8, AppRadius.md12, AppRadius.lg16, AppRadius.xl24, AppRadius.xxl32];

    expect(values.every((v) => v > 0), isTrue);
    expect(values, orderedEquals([...values]..sort()));
  });

  testWidgets('circular and border radii use the scaled value', (tester) async {
    await tester.pumpApp(const SizedBox());

    expect(AppRadius.circularMd12, Radius.circular(AppRadius.md12));
    expect(AppRadius.allLg16, BorderRadius.all(Radius.circular(AppRadius.lg16)));
    expect(AppRadius.zero, BorderRadius.zero);
  });
}
