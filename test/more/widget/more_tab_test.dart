import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/more/widget/more_tab.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  group('MoreTab', () {
    testWidgets('renders the title, icon and chevron without a subtitle', (tester) async {
      await tester.pumpApp(const MoreTab(title: 'Profile', icon: Icons.person));

      expect(find.text('Profile'), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('renders the subtitle when supplied', (tester) async {
      await tester.pumpApp(const MoreTab(title: 'Profile', subtitle: 'Edit details', icon: Icons.person));

      expect(find.text('Edit details'), findsOneWidget);
    });

    testWidgets('uses the accent colour for both icons when supplied', (tester) async {
      await tester.pumpApp(const MoreTab(title: 'Profile', icon: Icons.person, accentColor: Colors.red));

      expect(tester.widget<Icon>(find.byIcon(Icons.person)).color, Colors.red);
      expect(tester.widget<Icon>(find.byIcon(Icons.chevron_right)).color, Colors.red);
    });

    testWidgets('invokes onTap when tapped', (tester) async {
      var taps = 0;
      await tester.pumpApp(MoreTab(title: 'Profile', icon: Icons.person, onTap: () => taps++));
      await tester.tap(find.text('Profile'));

      expect(taps, 1);
    });

    testWidgets('does not throw when tapped without a handler', (tester) async {
      await tester.pumpApp(const MoreTab(title: 'Profile', icon: Icons.person));
      await tester.tap(find.text('Profile'));

      expect(tester.takeException(), isNull);
    });
  });
}
