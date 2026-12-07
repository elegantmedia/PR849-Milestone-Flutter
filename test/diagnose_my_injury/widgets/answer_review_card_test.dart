import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/diagnose_my_injury/widgets/answer_review_card.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_data.dart';

void main() {
  group('AnswerReviewCard', () {
    testWidgets('renders the title with each question and answer', (tester) async {
      await tester.pumpApp(const AnswerReviewCard(title: 'Injury', answers: testReviewAnswers));

      expect(find.text('Injury'), findsOneWidget);
      expect(find.text('Region'), findsOneWidget);
      expect(find.text('Knee'), findsOneWidget);
      expect(find.text('Side'), findsOneWidget);
      expect(find.text('Left'), findsOneWidget);
    });

    testWidgets('shows "Not provided" for blank answers', (tester) async {
      await tester.pumpApp(const AnswerReviewCard(title: 'Injury', answers: testReviewAnswers));

      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Not provided'), findsOneWidget);
    });

    testWidgets('renders only the title when there are no answers', (tester) async {
      await tester.pumpApp(const AnswerReviewCard(title: 'Injury', answers: {}));

      expect(find.text('Injury'), findsOneWidget);
      expect(find.text('Not provided'), findsNothing);
    });
  });
}
