import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/auth/auth.dart';
import 'package:milestone/utils/retry.dart';

import '../../helpers/test_data.dart';

void main() {
  group('AuthState', () {
    final session = Session.fromJson(testSessionJson);

    test('success states carry the session', () {
      expect(AuthSuccess(session: session).session, same(session));
      expect(AuthCodeVerified(session: session).session, same(session));
    });

    test('failure states carry their message', () {
      expect(const AuthFailed('a').message, 'a');
      expect(const AuthCodeResendFailed('b').message, 'b');
      expect(const AuthCodeVerificationFailed('c').message, 'c');
      expect(const AuthForgotPasswordSubmitFailed('d').message, 'd');
      expect(AuthSessionExpired(message: 'e').message, 'e');
      expect(AuthNoConnectivity(message: 'f').message, 'f');
    });

    test('AuthRetrying defaults to eight retries and is a loading state', () {
      final token = CancellationToken();
      final state = AuthRetrying(message: 'retrying', cancellationToken: token, retryCount: 2, lastError: 'boom');

      expect(state, isA<AuthLoading>());
      expect(state.maxRetries, 8);
      expect(state.retryCount, 2);
      expect(state.lastError, 'boom');
      expect(state.cancellationToken, same(token));
    });

    test('AuthRetryingFailed is a loading state with a message', () {
      final state = AuthRetryingFailed(message: 'gave up');

      expect(state, isA<AuthLoading>());
      expect(state.message, 'gave up');
    });
  });
}
