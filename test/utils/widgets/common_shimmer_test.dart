import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/utils/utils.dart';
import 'package:shimmer/shimmer.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  group('CommonShimmer', () {
    testWidgets('renders a rounded rectangle of the requested size', (tester) async {
      await tester.pumpApp(const Center(child: CommonShimmer(width: 100, height: 20, radius: 12)));

      final decoration = tester.widget<Container>(find.byType(Container).last).decoration! as BoxDecoration;
      expect(tester.getSize(find.byType(CommonShimmer)), const Size(100, 20));
      expect(decoration.shape, BoxShape.rectangle);
      expect(decoration.borderRadius, BorderRadius.circular(12));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('circle uses the diameter for both sides', (tester) async {
      await tester.pumpApp(const Center(child: CommonShimmer.circle(radius: 20)));

      final decoration = tester.widget<Container>(find.byType(Container).last).decoration! as BoxDecoration;
      expect(tester.getSize(find.byType(CommonShimmer)), const Size(40, 40));
      expect(decoration.shape, BoxShape.circle);
      expect(decoration.borderRadius, isNull);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('content wraps the supplied child', (tester) async {
      await tester.pumpApp(const CommonShimmer.content(child: Text('Skeleton')));

      expect(find.text('Skeleton'), findsOneWidget);
      expect(find.byType(Shimmer), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('applies margin only when supplied', (tester) async {
      await tester.pumpApp(const CommonShimmer(width: 10, height: 10, margin: EdgeInsets.all(7)));

      expect(
        tester.widget<Padding>(find.ancestor(of: find.byType(Shimmer), matching: find.byType(Padding)).first).padding,
        const EdgeInsets.all(7),
      );
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
