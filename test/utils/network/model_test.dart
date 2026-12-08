import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/network/model.dart';

import '../../helpers/test_data.dart';

void main() {
  group('ApiResponse.fromJson', () {
    test('builds a success response with payload and paginator', () {
      final response = ApiResponse.fromJson(testApiSuccessJson);

      expect(response, isA<ApiSuccessResponse>());
      expect(response.isSuccess, isTrue);
      expect(response.isFailure, isFalse);
      expect(response.message, 'OK');
      expect(response.data, {'id': 1});
      expect(response.isPaginated, isTrue);
      expect(response.paginator!.currentPage, 2);
      expect(response.paginator!.hasNextPage, isTrue);
    });

    test('builds a failure response when result is false', () {
      final response = ApiResponse.fromJson(testApiFailureJson);

      expect(response, isA<ApiFailureResponse>());
      expect(response.isFailure, isTrue);
      expect(response.message, 'Invalid credentials');
      expect(response.data, isNull);
    });

    test('treats a missing result as an unknown failure', () {
      final response = ApiResponse.fromJson(const {});

      expect(response.isFailure, isTrue);
      expect(response.message, 'Unknown error');
    });

    test('uses a default message and no payload when absent', () {
      final response = ApiResponse.fromJson(const {'result': true});

      expect(response.isSuccess, isTrue);
      expect(response.message, 'Unknown error');
      expect(response.data, isNull);
      expect(response.isPaginated, isFalse);
    });

    test('fromException and fromError create failures', () {
      expect(ApiResponse.fromException(Exception('x')).message, contains('x'));
      expect(ApiResponse.fromException(Exception('x')).isFailure, isTrue);
      expect(ApiResponse.fromError('bad').message, 'bad');
    });
  });

  group('tryParse helpers', () {
    test('tryParseBool', () {
      expect(tryParseBool(true), isTrue);
      expect(tryParseBool(1), isTrue);
      expect(tryParseBool(0), isFalse);
      expect(tryParseBool('1'), isTrue);
      expect(tryParseBool('true'), isFalse);
      expect(tryParseBool(null), isFalse);
      expect(tryParseBool(null, defaultValue: true), isTrue);
    });

    test('tryParseString', () {
      expect(tryParseString('a'), 'a');
      expect(tryParseString(5), '5');
      expect(tryParseString(true), 'true');
      expect(tryParseString(null), '');
      expect(tryParseString(null, defaultValue: 'x'), 'x');
    });

    test('tryParseInt', () {
      expect(tryParseInt(3), 3);
      expect(tryParseInt('7'), 7);
      expect(tryParseInt('abc'), 0);
      expect(tryParseInt('abc', defaultValue: -1), -1);
      expect(tryParseInt(true), 1);
      expect(tryParseInt(false), 0);
      expect(tryParseInt(null), 0);
    });

    test('tryParseDouble', () {
      expect(tryParseDouble(1.5), 1.5);
      expect(tryParseDouble(2), 2.0);
      expect(tryParseDouble('2.5'), 2.5);
      expect(tryParseDouble('abc'), 0);
      expect(tryParseDouble(true), 1);
      expect(tryParseDouble(null, defaultValue: 9), 9);
    });
  });

  group('Paginator', () {
    test('fromJson parses mixed types and round-trips through toJson', () {
      final paginator = Paginator.fromJson(testApiSuccessJson['paginator']! as Map<String, dynamic>);

      expect(paginator.currentPage, 2);
      expect(paginator.perPage, 10);
      expect(paginator.total, 35);
      expect(paginator.toJson()['next_page_url'], 'https://example.invalid/items?page=3');
      expect(paginator.toString(), contains('currentPage: 2'));
    });

    test('has no next page when the url is null', () {
      final paginator = Paginator.fromJson(const {'current_page': 1});

      expect(paginator.hasNextPage, isFalse);
      expect(paginator.lastPage, 0);
    });
  });
}
