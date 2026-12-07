import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/diagnose_my_injury/model/diagnosis_option.dart';

void main() {
  group('DiagnosisOption', () {
    test('stores value and label with no description by default', () {
      const option = DiagnosisOption('knee', 'Knee');

      expect(option.value, 'knee');
      expect(option.label, 'Knee');
      expect(option.description, isNull);
    });

    test('stores an optional description', () {
      const option = DiagnosisOption('knee', 'Knee', description: 'Front of leg');

      expect(option.description, 'Front of leg');
    });
  });
}
