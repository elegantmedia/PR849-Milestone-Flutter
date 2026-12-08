import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/app/controller/theme.dart';
import 'package:milestone/profile/widgets/user_detail_item.dart';
import 'package:milestone/utils/utils.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUp(() {
    GetIt.instance.registerSingleton<ThemeServiceProvider>(ThemeServiceProvider());
  });

  tearDown(() async {
    await GetIt.instance.reset();
  });

  group('UserDetailItem', () {
    testWidgets('shows the title and trimmed value', (tester) async {
      await tester.pumpApp(const UserDetailItem(title: 'Email', value: '  john@example.com  '));

      expect(find.text('Email'), findsOneWidget);
      expect(find.text('john@example.com'), findsOneWidget);
    });

    testWidgets('shows "Not provided" for null, empty and whitespace values', (tester) async {
      for (final value in [null, '', '   ']) {
        await tester.pumpApp(UserDetailItem(title: 'Phone', value: value));

        expect(find.text('Not provided'), findsOneWidget, reason: 'value: "$value"');
      }
    });
  });
}
