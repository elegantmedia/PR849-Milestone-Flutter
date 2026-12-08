import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/widgets/input_formatters.dart';

TextEditingValue _value(String text, {int? offset}) =>
    TextEditingValue(text: text, selection: TextSelection.collapsed(offset: offset ?? text.length));

void main() {
  group('CardExpirationFormatter', () {
    final formatter = CardExpirationFormatter();
    String format(String text) => formatter.formatEditUpdate(TextEditingValue.empty, _value(text)).text;

    test('inserts the slash after the month', () {
      expect(format('12'), '12');
      expect(format('123'), '12/3');
      expect(format('1225'), '12/25');
    });

    test('does not duplicate an existing slash', () {
      expect(format('12/25'), '12/25');
    });

    test('handles empty input and keeps the cursor at the end', () {
      expect(format(''), '');
      final result = formatter.formatEditUpdate(TextEditingValue.empty, _value('1225'));
      expect(result.selection.baseOffset, 5);
    });
  });

  group('CardNumberTextInputFormatter', () {
    final formatter = CardNumberTextInputFormatter();
    String format(String text) => formatter.formatEditUpdate(TextEditingValue.empty, _value(text)).text;

    test('groups digits in fours without a trailing space', () {
      expect(format('1234'), '1234');
      expect(format('12345'), '1234 5');
      expect(format('1234567890123456'), '1234 5678 9012 3456');
    });

    test('returns empty input untouched', () {
      expect(format(''), '');
    });

    test('leaves the value alone when the cursor is at the start', () {
      final input = _value('1234567', offset: 0);

      expect(formatter.formatEditUpdate(TextEditingValue.empty, input).text, '1234567');
    });

    test('moves the cursor to the end of the formatted text', () {
      final result = formatter.formatEditUpdate(TextEditingValue.empty, _value('12345'));

      expect(result.selection.baseOffset, 6);
    });
  });
}
