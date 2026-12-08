import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/network/exception.dart';

DioException _dioError({
  DioExceptionType type = DioExceptionType.badResponse,
  Object? data,
  int? statusCode,
  Object? error,
  String? message,
}) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: type,
    error: error,
    message: message,
    response: data == null && statusCode == null
        ? null
        : Response<dynamic>(requestOptions: options, data: data, statusCode: statusCode),
  );
}

ApiError _catch(Exception e) {
  try {
    onError<void>(e);
  } on ApiError catch (error) {
    return error;
  }
  fail('onError should always throw an ApiError');
}

void main() {
  group('ApiError', () {
    test('defaults to status code 500', () {
      expect(ApiError(message: 'boom').statusCode, 500);
    });

    test('fromJson reads the message and supplied status code', () {
      final error = ApiError.fromJson({'message': 'Nope'}, statusCode: 422);

      expect(error.message, 'Nope');
      expect(error.statusCode, 422);
    });

    test('toJson, clone, toString and errorMessage reflect the message', () {
      final error = ApiError(message: 'Nope', statusCode: 422);
      final copy = error.clone();

      expect(error.toJson(), {'message': 'Nope'});
      expect(copy.message, 'Nope');
      expect(copy.statusCode, 0);
      expect(error.errorMessage, 'Nope');
      expect(error.toString(), 'Error: Nope');
    });
  });

  group('onError', () {
    test('maps connectivity and timeout failures to a network error', () {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        final error = _catch(_dioError(type: type));

        expect(error.statusCode, 0);
        expect(error.message, 'Network error. Please check your internet connection.');
      }
    });

    test('treats the offline interceptor error as a network error', () {
      final error = _catch(_dioError(error: 'No internet connection'));

      expect(error.statusCode, 0);
    });

    test('parses a JSON error body with the response status code', () {
      final error = _catch(_dioError(data: {'message': 'Invalid credentials'}, statusCode: 401));

      expect(error.message, 'Invalid credentials');
      expect(error.statusCode, 401);
    });

    test('uses status code 0 when the response has none', () {
      final error = _catch(_dioError(data: {'message': 'Oops'}));

      expect(error.statusCode, 0);
    });

    test('falls back to the Dio message for a non-JSON body', () {
      final error = _catch(_dioError(data: 'html', statusCode: 500, message: 'Server exploded'));

      expect(error.message, 'Server exploded');
      expect(error.statusCode, 400);
    });

    test('falls back to Unknown Error when nothing is supplied', () {
      final error = _catch(_dioError());

      expect(error.message, 'Unknown Error');
    });

    test('wraps non-Dio exceptions', () {
      final error = _catch(const FormatException('bad'));

      expect(error.message, contains('bad'));
      expect(error.statusCode, 400);
    });

    test('wraps a malformed JSON error body instead of leaking a cast error', () {
      final error = _catch(_dioError(data: {'message': 42}, statusCode: 400));

      expect(error.statusCode, 400);
    });
  });
}
