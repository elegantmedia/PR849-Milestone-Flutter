import 'dart:async';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:milestone/app/controller/states.dart';
import 'package:milestone/auth/auth.dart';
import 'package:milestone/utils/network/connectivity_service.dart';
import 'package:milestone/utils/settings.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/test_data.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late Directory tempDir;
  late Box<bool> box;
  late MockConnectivityService connectivity;
  late StreamController<bool> connectivityChanges;
  late AppStates states;

  setUp(() async {
    dotenv.loadFromString(envString: testEnvString);
    tempDir = Directory.systemTemp.createTempSync('hive_app_states_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<bool>('states');
    connectivityChanges = StreamController<bool>.broadcast();
    connectivity = MockConnectivityService();
    when(() => connectivity.hasConnectivity()).thenAnswer((_) async => true);
    when(() => connectivity.onConnectivityChanged).thenAnswer((_) => connectivityChanges.stream);
    GetIt.instance
      ..registerSingleton<AppSettings>(AppSettings(AppEnvironment.development))
      ..registerSingleton<ConnectivityService>(connectivity);
    states = AppStates();
  });

  tearDown(() async {
    await connectivityChanges.close();
    await Hive.close();
    await tempDir.delete(recursive: true);
    await GetIt.instance.reset();
  });

  group('AppStates defaults', () {
    test('starts logged out, connected, uninitialised and without the tutorial', () {
      expect(states.isLogin, isFalse);
      expect(states.currentSession, isNull);
      expect(states.hasInternetConnection, isTrue);
      expect(states.isInitialized, isFalse);
      expect(states.isTutorialShown, isFalse);
      expect(states.isCodeVerified, isFalse);
      expect(states.isAccountCompleted, isFalse);
      expect(states.homePrefix, '/shell');
    });
  });

  group('AppStates session', () {
    test('setting a session logs in, exposes its flags and notifies', () {
      var notifications = 0;
      states
        ..addListener(() => notifications++)
        ..currentSession = Session.fromJson(testSessionJson);

      expect(states.isLogin, isTrue);
      expect(states.isCodeVerified, isTrue);
      expect(states.isAccountCompleted, isTrue);
      expect(notifications, 1);
    });

    test('flags follow an unverified, incomplete session', () {
      states.currentSession = Session(userId: 'u', accessToken: 't', createdAt: DateTime(2026));

      expect(states.isLogin, isTrue);
      expect(states.isCodeVerified, isFalse);
      expect(states.isAccountCompleted, isFalse);
    });

    test('clearing the session logs out', () {
      states
        ..currentSession = Session.fromJson(testSessionJson)
        ..currentSession = null;

      expect(states.isLogin, isFalse);
    });
  });

  group('AppStates notifications', () {
    test('connectivity only notifies when the value changes', () {
      var notifications = 0;
      states
        ..addListener(() => notifications++)
        ..hasInternetConnection = true
        ..hasInternetConnection = false
        ..hasInternetConnection = false;

      expect(notifications, 1);
      expect(states.hasInternetConnection, isFalse);
    });

    test('isInitialized always notifies', () {
      var notifications = 0;
      states
        ..addListener(() => notifications++)
        ..isInitialized = true
        ..isInitialized = true;

      expect(notifications, 2);
      expect(states.isInitialized, isTrue);
    });
  });

  group('AppStates tutorial flag', () {
    test('is persisted when set', () async {
      states.isTutorialShown = true;
      await Future<void>.delayed(Duration.zero);

      expect(states.isTutorialShown, isTrue);
      expect(box.get('isTutorialShown'), isTrue);
    });

    test('is restored from storage on app start', () async {
      await box.put('isTutorialShown', true);

      await states.onAppStart();

      expect(states.isTutorialShown, isTrue);
    });
  });

  group('AppStates.onAppStart', () {
    test('reads the initial connectivity', () async {
      when(() => connectivity.hasConnectivity()).thenAnswer((_) async => false);

      await states.onAppStart();

      expect(states.hasInternetConnection, isFalse);
    });

    test('tracks connectivity changes afterwards', () async {
      await states.onAppStart();

      connectivityChanges.add(false);
      await Future<void>.delayed(Duration.zero);
      expect(states.hasInternetConnection, isFalse);

      connectivityChanges.add(true);
      await Future<void>.delayed(Duration.zero);
      expect(states.hasInternetConnection, isTrue);
    });
  });
}
