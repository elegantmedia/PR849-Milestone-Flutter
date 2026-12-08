import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/profile/profile.dart';

import '../../helpers/test_data.dart';

void main() {
  group('ProfileState', () {
    test('ProfileLoaded exposes the profile', () {
      final profile = UserProfile.fromJson(mockUserProfileJson);

      expect(ProfileLoaded(profile).userProfile, same(profile));
    });

    test('failure states carry their message', () {
      expect(const ProfileLoadFailed('load').message, 'load');
      expect(const ProfileUpdateFailed('update').message, 'update');
      expect(const ProfileDeleteFailed('delete').message, 'delete');
    });

    test('ProfileImageUpload is a loading state with a message', () {
      final state = ProfileImageUpload('uploading');

      expect(state, isA<ProfileLoading>());
      expect(state.message, 'uploading');
    });

    test('simple states are distinct ProfileState types', () {
      final states = <ProfileState>[ProfileInitial(), ProfileLoading(), ProfileUpdated(), ProfileDeleted()];

      expect(states.map((s) => s.runtimeType).toSet(), hasLength(4));
    });
  });
}
