import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:milestone/auth/auth.dart';
import 'package:milestone/profile/profile.dart';
import 'package:milestone/utils/settings.dart';

import '../../helpers/test_data.dart';

/// In-memory fake of the repository calls so no network or canned data is used.
class _FakeAuthService extends AuthService {
  Exception? error;
  final calls = <String>[];

  @override
  Future<UserProfileWithToken> logIn(LogInRequestModel request) async {
    calls.add('logIn:${request.email}');
    if (error != null) throw error!;
    return UserProfileWithToken.fromJson(mockUserProfileWithTokenJson);
  }

  @override
  Future<UserProfileWithToken> register(RegisterRequestModel request) async {
    calls.add('register:${request.email}');
    if (error != null) throw error!;
    return UserProfileWithToken.fromJson(mockUserProfileWithTokenJson);
  }

  @override
  Future<UserProfile> verifyEmail({required String code, required String token}) async {
    calls.add('verify:$code:$token');
    if (error != null) throw error!;
    return UserProfile.fromJson(mockUserProfileJson);
  }

  @override
  Future<bool> resendVerifyCode({required String token}) async {
    calls.add('resend:$token');
    if (error != null) throw error!;
    return true;
  }

  @override
  Future<bool> logOut({required String token}) async {
    calls.add('logOut:$token');
    if (error != null) throw error!;
    return true;
  }
}

void main() {
  late Directory tempDir;
  late Box<String> box;
  late _FakeAuthService service;
  late UserProfileService profileService;

  Future<void> storeSession({bool verified = false}) {
    return box.put('session', jsonEncode({...testSessionJson, 'is_email_verified': verified}));
  }

  setUp(() async {
    dotenv.loadFromString(envString: testEnvString);
    GetIt.instance
      ..registerSingleton<AppSettings>(AppSettings(AppEnvironment.development))
      ..registerSingleton<UserProfileService>(profileService = UserProfileService());
    tempDir = Directory.systemTemp.createTempSync('hive_auth_service_test');
    Hive.init(tempDir.path);
    box = await Hive.openBox<String>('session');
    service = _FakeAuthService();
  });

  tearDown(() async {
    profileService.dispose();
    await Hive.close();
    await tempDir.delete(recursive: true);
    await GetIt.instance.reset();
  });

  group('AuthService.login', () {
    test('emits loading then success, stores the session and caches the profile', () async {
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthSuccess>().having((s) => s.session.accessToken, 'token', testToken)]),
      );

      await service.login(testEmail, testPassword);

      await states;
      expect(service.calls, ['logIn:$testEmail']);
      expect((jsonDecode(box.get('session')!) as Map<String, dynamic>)['access_token'], testToken);
      expect(profileService.userProfile!.uuid, testUuid);
    });

    test('emits AuthFailed and stores nothing when the request fails', () async {
      service.error = Exception('Invalid credentials');
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([
          isA<AuthLoading>(),
          isA<AuthFailed>().having((s) => s.message, 'message', contains('Invalid credentials')),
        ]),
      );

      await service.login(testEmail, 'wrong');

      await states;
      expect(box.get('session'), isNull);
    });
  });

  group('AuthService.signUp', () {
    test('registers, stores the session and emits success', () async {
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthSuccess>()]),
      );

      await service.signUp(email: testEmail, firstName: 'John', lastName: 'Doe', password: testPassword);

      await states;
      expect(service.calls, ['register:$testEmail']);
      expect(box.get('session'), isNotNull);
    });

    test('emits AuthFailed on error', () async {
      service.error = Exception('Email taken');
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthFailed>()]));

      await service.signUp(email: testEmail, firstName: 'John', lastName: 'Doe', password: testPassword);

      await states;
      expect(box.get('session'), isNull);
    });
  });

  group('AuthService.verify', () {
    test('fails when there is no stored session', () async {
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthCodeVerificationFailed>()]),
      );

      await service.verify('123456');

      await states;
      expect(service.calls, isEmpty);
    });

    test('verifies with the stored token and keeps that token', () async {
      await storeSession();
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthCodeVerified>().having((s) => s.session.isEmailVerified, 'verified', isTrue)]),
      );

      await service.verify('123456');

      await states;
      expect(service.calls, ['verify:123456:$testToken']);
      expect((jsonDecode(box.get('session')!) as Map<String, dynamic>)['is_email_verified'], isTrue);
    });

    test('emits a failure state when verification is rejected', () async {
      await storeSession();
      service.error = Exception('Bad code');
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthCodeVerificationFailed>()]),
      );

      await service.verify('000000');

      await states;
    });
  });

  group('AuthService.resendVerificationCode', () {
    test('fails without a stored session', () async {
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthCodeResendFailed>()]));

      await service.resendVerificationCode();

      await states;
    });

    test('resends with the stored token', () async {
      await storeSession();
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthCodeResent>()]));

      await service.resendVerificationCode();

      await states;
      expect(service.calls, ['resend:$testToken']);
    });
  });

  group('AuthService.forgotPassword', () {
    test('succeeds for the demo account', () async {
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthForgotPasswordSubmitSuccess>()]),
      );

      await service.forgotPassword('demo@demo.com');

      await states;
    });

    test('fails for any other email', () async {
      final states = expectLater(
        service.onAuthStateChanges,
        emitsInOrder([isA<AuthLoading>(), isA<AuthForgotPasswordSubmitFailed>()]),
      );

      await service.forgotPassword('other@example.com');

      await states;
    });
  });

  group('AuthService.logout', () {
    test('fails without a stored session', () async {
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthFailed>()]));

      await service.logout();

      await states;
    });

    test('logs out, deletes the stored session and emits AuthLogout', () async {
      await storeSession();
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthLogout>()]));

      await service.logout();

      await states;
      expect(service.calls, ['logOut:$testToken']);
      expect(box.get('session'), isNull);
    });

    test('keeps the session when the server rejects the logout', () async {
      await storeSession();
      service.error = Exception('Server down');
      final states = expectLater(service.onAuthStateChanges, emitsInOrder([isA<AuthLoading>(), isA<AuthFailed>()]));

      await service.logout();

      await states;
      expect(box.get('session'), isNotNull);
    });
  });

  group('AuthService.refreshSession', () {
    test('emits AuthInitial for an unverified session', () async {
      await storeSession();
      final states = expectLater(service.onAuthStateChanges, emits(isA<AuthInitial>()));

      await service.refreshSession();

      await states;
    });
  });
}
