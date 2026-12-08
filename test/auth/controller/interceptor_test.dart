import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:milestone/auth/controller/interceptor.dart';
import 'package:milestone/utils/settings.dart';

import '../../helpers/test_data.dart';

/// Captures outgoing requests instead of touching the network.
class _CapturingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    return ResponseBody.fromString('{}', 200, headers: {
      Headers.contentTypeHeader: ['application/json'],
    },);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory tempDir;
  late Box<String> box;
  late _CapturingAdapter adapter;

  Dio buildDio({bool rejectIfNoSession = false}) {
    return Dio(BaseOptions(baseUrl: 'https://example.invalid'))
      ..httpClientAdapter = adapter
      ..interceptors.add(AuthInterceptor(rejectIfNoSession: rejectIfNoSession));
  }

  setUp(() async {
    dotenv.loadFromString(envString: testEnvString);
    GetIt.instance.registerSingleton<AppSettings>(AppSettings(AppEnvironment.development));
    tempDir = Directory.systemTemp.createTempSync('hive_interceptor_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('session');
    adapter = _CapturingAdapter();
  });

  tearDown(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
    await GetIt.instance.reset();
  });

  group('AuthInterceptor', () {
    test('getCurrentSession returns null when nothing is stored', () async {
      expect(await AuthInterceptor().getCurrentSession(), isNull);
    });

    test('getCurrentSession decodes the stored session', () async {
      await box.put('session', jsonEncode(testSessionJson));

      final session = await AuthInterceptor().getCurrentSession();

      expect(session!.userId, testUuid);
      expect(session.accessToken, testToken);
    });

    test('adds the access token header for protected endpoints', () async {
      await box.put('session', jsonEncode(testSessionJson));

      await buildDio().get<dynamic>('/profile');

      expect(adapter.requests.single.headers['x-access-token'], testToken);
    });

    test('does not add a token for public endpoints', () async {
      await box.put('session', jsonEncode(testSessionJson));

      for (final path in ['/login', '/register', '/password/email', '/login?x=1']) {
        await buildDio().get<dynamic>(path);
      }

      expect(adapter.requests.every((r) => !r.headers.containsKey('x-access-token')), isTrue);
    });

    test('does not treat look-alike paths as public', () async {
      await box.put('session', jsonEncode(testSessionJson));

      await buildDio().get<dynamic>('/malicious/login');

      expect(adapter.requests.single.headers['x-access-token'], testToken);
    });

    test('passes the request through without a token when there is no session', () async {
      await buildDio().get<dynamic>('/profile');

      expect(adapter.requests.single.headers.containsKey('x-access-token'), isFalse);
    });

    test('rejects protected requests without a session when configured to', () async {
      await expectLater(
        buildDio(rejectIfNoSession: true).get<dynamic>('/profile'),
        throwsA(isA<DioException>().having((e) => e.error, 'error', 'No session found, please login.')),
      );
      expect(adapter.requests, isEmpty);
    });

    test('still allows public endpoints without a session when rejecting', () async {
      await buildDio(rejectIfNoSession: true).get<dynamic>('/login');

      expect(adapter.requests, hasLength(1));
    });
  });
}
