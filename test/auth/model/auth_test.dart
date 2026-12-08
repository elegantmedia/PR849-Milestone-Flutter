import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/auth/model/auth.dart';

import '../../helpers/test_data.dart';

void main() {
  group('RegisterRequestModel', () {
    RegisterRequestModel build({String? pushToken}) => RegisterRequestModel(
          email: testEmail,
          firstName: 'John',
          lastName: 'Doe',
          password: testPassword,
          deviceId: 'device-1',
          deviceType: 'iOS',
          devicePushToken: pushToken,
        );

    test('toJson uses the API field names', () {
      expect(build(pushToken: 'push').toJson(), {
        'email': testEmail,
        'firstName': 'John',
        'lastName': 'Doe',
        'password': testPassword,
        'device_id': 'device-1',
        'device_type': 'iOS',
        'device_push_token': 'push',
      });
    });

    test('toFormData omits a null push token', () {
      final keys = build().toFormData().fields.map((e) => e.key);

      expect(keys, isNot(contains('device_push_token')));
      expect(keys, contains('email'));
    });

    test('toFormData includes a supplied push token', () {
      final fields = Map.fromEntries(build(pushToken: 'push').toFormData().fields);

      expect(fields['device_push_token'], 'push');
    });

    test('toString does not expose the push token', () {
      expect(build(pushToken: 'secret-token').toString(), isNot(contains('secret-token')));
    });
  });

  group('LogInRequestModel', () {
    LogInRequestModel build({String? pushToken}) => LogInRequestModel(
          email: testEmail,
          password: testPassword,
          deviceId: 'device-1',
          deviceType: 'Android',
          devicePushToken: pushToken,
        );

    test('toJson uses the API field names', () {
      expect(build().toJson(), {
        'email': testEmail,
        'password': testPassword,
        'device_id': 'device-1',
        'device_type': 'Android',
        'device_push_token': null,
      });
    });

    test('toFormData omits null values only', () {
      final fields = Map.fromEntries(build().toFormData().fields);

      expect(fields.keys, unorderedEquals(['email', 'password', 'device_id', 'device_type']));
    });

    test('toString names the model', () {
      expect(build().toString(), startsWith('LogInRequestModel('));
    });
  });
}
