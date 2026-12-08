import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:milestone/profile/profile.dart';
import 'package:milestone/utils/settings.dart';

import '../../helpers/test_data.dart';

/// In-memory fake of the network-facing repository methods.
class _FakeProfileService extends UserProfileService {
  Exception? error;
  UserProfile? profile;
  int deleteCalls = 0;
  UpdateProfileRequest? lastUpdate;

  @override
  Future<UserProfile> getProfile() async {
    if (error != null) throw error!;
    return profile!;
  }

  @override
  Future<UserProfile> updateProfile(UpdateProfileRequest request) async {
    lastUpdate = request;
    if (error != null) throw error!;
    return profile!;
  }

  @override
  Future<bool> deleteProfile() async {
    deleteCalls++;
    if (error != null) throw error!;
    return true;
  }
}

void main() {
  late _FakeProfileService service;

  setUp(() {
    dotenv.loadFromString(envString: testEnvString);
    GetIt.instance.registerSingleton<AppSettings>(AppSettings(AppEnvironment.development));
    service = _FakeProfileService()..profile = UserProfile.fromJson(mockUserProfileJson);
  });

  tearDown(() async {
    service.dispose();
    await GetIt.instance.reset();
  });

  group('UserProfileService', () {
    test('starts in the initial state with no profile', () {
      expect(service.currentProfileState, isA<ProfileInitial>());
      expect(service.userProfile, isNull);
    });

    test('fetchUserProfile emits loading then loaded and caches the profile', () async {
      final states = expectLater(
        service.profileStateStream,
        emitsInOrder([
          isA<ProfileInitial>(),
          isA<ProfileLoading>(),
          isA<ProfileLoaded>().having((s) => s.userProfile.uuid, 'uuid', testUuid),
        ]),
      );

      await service.fetchUserProfile();

      await states;
      expect(service.userProfile!.firstName, 'John');
    });

    test('fetchUserProfile emits ProfileLoadFailed with the error message', () async {
      service.error = Exception('Network error');

      await service.fetchUserProfile();

      final state = service.currentProfileState;
      expect(state, isA<ProfileLoadFailed>());
      expect((state as ProfileLoadFailed).message, contains('Network error'));
      expect(service.userProfile, isNull);
    });

    test('updateUserProfile sends the request and stores the result', () async {
      final request = UpdateProfileRequest(name: 'Jane Smith');

      await service.updateUserProfile(request);

      expect(service.lastUpdate, same(request));
      expect(service.currentProfileState, isA<ProfileLoaded>());
      expect(service.userProfile, isNotNull);
    });

    test('updateUserProfile reports failures as ProfileLoadFailed', () async {
      service.error = Exception('Validation failed');

      await service.updateUserProfile(UpdateProfileRequest(name: ''));

      expect(service.currentProfileState, isA<ProfileLoadFailed>());
    });

    test('deleteUserAccount clears the profile and emits ProfileDeleted', () async {
      await service.fetchUserProfile();

      await service.deleteUserAccount();

      expect(service.deleteCalls, 1);
      expect(service.userProfile, isNull);
      expect(service.currentProfileState, isA<ProfileDeleted>());
    });

    test('deleteUserAccount keeps the profile and emits ProfileDeleteFailed on error', () async {
      await service.fetchUserProfile();
      service.error = Exception('Forbidden');

      await service.deleteUserAccount();

      expect(service.userProfile, isNotNull);
      expect(service.currentProfileState, isA<ProfileDeleteFailed>());
    });

    test('setting the profile notifies listeners', () {
      var notifications = 0;
      service
        ..addListener(() => notifications++)
        ..userProfile = UserProfile.fromJson(mockUserProfileJson);

      expect(notifications, 1);
    });
  });
}
