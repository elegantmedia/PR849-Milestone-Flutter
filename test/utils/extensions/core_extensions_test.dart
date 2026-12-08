import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/extensions/core_extensions.dart';

void main() {
  group('StringExtensions (nullable)', () {
    test('orEmpty returns the value, the default or an empty string', () {
      const String? none = null;

      expect('a'.orEmpty(), 'a');
      expect(none.orEmpty(), '');
      expect(none.orEmpty('Guest'), 'Guest');
    });

    test('isNullOrEmpty and isNotNullOrEmpty', () {
      const String? none = null;

      expect(none.isNullOrEmpty, isTrue);
      expect(''.isNullOrEmpty, isTrue);
      expect('a'.isNullOrEmpty, isFalse);
      expect('a'.isNotNullOrEmpty, isTrue);
      expect(none.isNotNullOrEmpty, isFalse);
    });
  });

  group('StringUtils', () {
    test('capitalize handles empty and single characters', () {
      expect('hello'.capitalize, 'Hello');
      expect(''.capitalize, '');
      expect('a'.capitalize, 'A');
    });

    test('isValidEmail', () {
      expect('test@example.com'.isValidEmail, isTrue);
      expect('invalid-email'.isValidEmail, isFalse);
      expect('missing@tld'.isValidEmail, isFalse);
      expect(''.isValidEmail, isFalse);
    });

    test('isValidPassword requires 8 characters, a letter and a number', () {
      expect('Passw0rd'.isValidPassword, isTrue);
      expect('Pass0rd'.isValidPassword, isFalse);
      expect('Password'.isValidPassword, isFalse);
      expect('12345678'.isValidPassword, isFalse);
      expect(''.isValidPassword, isFalse);
    });

    test('toTitleCase capitalises each word', () {
      expect('hello big world'.toTitleCase, 'Hello Big World');
      expect(''.toTitleCase, '');
    });

    test('limit truncates only when needed', () {
      expect('abcdef'.limit(3), 'abc...');
      expect('abc'.limit(3), 'abc');
      expect('ab'.limit(3), 'ab');
    });

    test('toInt and toDouble fall back to zero', () {
      expect('42'.toInt, 42);
      expect('x'.toInt, 0);
      expect('1.5'.toDouble, 1.5);
      expect('x'.toDouble, 0.0);
    });
  });

  group('ListExtensions', () {
    test('safeElementAt is bounds-safe', () {
      const List<int>? none = null;
      final list = [1, 2];

      expect(list.safeElementAt(0), 1);
      expect(list.safeElementAt(2), isNull);
      expect(list.safeElementAt(-1), isNull);
      expect(none.safeElementAt(0), isNull);
    });

    test('isNullOrEmpty', () {
      const List<int>? none = null;

      expect(none.isNullOrEmpty, isTrue);
      expect(<int>[].isNullOrEmpty, isTrue);
      expect([1].isNullOrEmpty, isFalse);
    });

    test('random returns a member of the iterable', () {
      final values = [1, 2, 3];

      expect(values, contains(values.random));
    });
  });

  group('DateTimeExtensions', () {
    test('format applies the pattern', () {
      expect(DateTime(2026, 1, 2).format('dd MMM yyyy'), '02 Jan 2026');
    });

    test('isToday and isYesterday', () {
      final now = DateTime.now();

      expect(now.isToday, isTrue);
      expect(now.subtract(const Duration(days: 1)).isToday, isFalse);
      expect(now.subtract(const Duration(days: 1)).isYesterday, isTrue);
      expect(now.isYesterday, isFalse);
    });

    test('daysBetween is absolute and ignores time of day', () {
      final start = DateTime(2023, 1, 1, 23);
      final end = DateTime(2023, 1, 5, 1);

      expect(start.daysBetween(end), 4);
      expect(end.daysBetween(start), 4);
      expect(start.daysBetween(start), 0);
    });

    test('formatWithSuffix uses the right ordinal', () {
      expect(DateTime(2026).formatWithSuffix, '1st January 2026');
      expect(DateTime(2026, 1, 2).formatWithSuffix, '2nd January 2026');
      expect(DateTime(2026, 1, 3).formatWithSuffix, '3rd January 2026');
      expect(DateTime(2026, 1, 4).formatWithSuffix, '4th January 2026');
      expect(DateTime(2026, 1, 11).formatWithSuffix, '11th January 2026');
      expect(DateTime(2026, 1, 21).formatWithSuffix, '21st January 2026');
      expect(DateTime(2026, 1, 22).formatWithSuffix, '22nd January 2026');
      expect(DateTime(2026, 1, 23).formatWithSuffix, '23rd January 2026');
      expect(DateTime(2026, 1, 31).formatWithSuffix, '31st January 2026');
    });
  });

  group('DateStringExtensions', () {
    test('toDateTime parses ISO strings and rejects bad input', () {
      const String? none = null;

      expect('2026-01-06T12:00:00'.toDateTime, DateTime(2026, 1, 6, 12));
      expect('invalid'.toDateTime, isNull);
      expect(none.toDateTime, isNull);
    });

    test('formatDate falls back to the original or empty string', () {
      const String? none = null;

      expect('2026-01-06'.formatDate('dd MMM yyyy'), '06 Jan 2026');
      expect('invalid'.formatDate('dd MMM yyyy'), 'invalid');
      expect(none.formatDate('dd MMM yyyy'), '');
    });

    test('formatWithSuffix on strings', () {
      const String? none = null;

      expect('2026-01-01'.formatWithSuffix, '1st January 2026');
      expect('invalid'.formatWithSuffix, 'invalid');
      expect(none.formatWithSuffix, '');
    });

    test('daysBetween accepts strings and DateTimes', () {
      const String? none = null;

      expect('2023-01-01'.daysBetween(DateTime(2023, 1, 5)), 4);
      expect('2023-01-01'.daysBetween('2023-01-05'), 4);
      expect('2023-01-01'.daysBetween('invalid'), 0);
      expect('2023-01-01'.daysBetween(42), 0);
      expect('invalid'.daysBetween('2023-01-05'), 0);
      expect(none.daysBetween('2023-01-05'), 0);
    });
  });
}
