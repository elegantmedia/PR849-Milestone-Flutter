import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/network/endpoints.dart';

void main() {
  test('auth endpoints are relative paths', () {
    const endpoints = [
      AuthEndpoints.register,
      AuthEndpoints.login,
      AuthEndpoints.logout,
      AuthEndpoints.resendCode,
      AuthEndpoints.verifyEmail,
      AuthEndpoints.forgotPassword,
      AuthEndpoints.profile,
    ];

    expect(endpoints.every((e) => e.startsWith('/')), isTrue);
    expect(endpoints.toSet(), hasLength(endpoints.length));
    expect(AuthEndpoints.login, '/login');
  });
}
