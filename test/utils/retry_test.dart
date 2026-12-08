import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/retry.dart';

class _FixedRandom implements math.Random {
  _FixedRandom(this.value);
  final double value;

  @override
  bool nextBool() => false;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
}


void main() {
  group('ExponentialBackoffStrategy', () {
    test('returns zero for non-positive attempts', () {
      expect(const ExponentialBackoffStrategy().getDelay(0), Duration.zero);
      expect(const ExponentialBackoffStrategy().getDelay(-3), Duration.zero);
    });

    test('doubles each attempt when jitter is neutral', () {
      final strategy = ExponentialBackoffStrategy(random: _FixedRandom(0.5));

      expect(strategy.getDelay(1), const Duration(milliseconds: 400));
      expect(strategy.getDelay(2), const Duration(milliseconds: 800));
    });

    test('applies jitter within the randomisation factor', () {
      final low = ExponentialBackoffStrategy(random: _FixedRandom(0)).getDelay(1);
      final high = ExponentialBackoffStrategy(random: _FixedRandom(1)).getDelay(1);

      expect(low, const Duration(milliseconds: 300));
      expect(high, const Duration(milliseconds: 500));
    });

    test('caps at maxDelay, including for very large attempt counts', () {
      final strategy = ExponentialBackoffStrategy(random: _FixedRandom(0.5));

      expect(strategy.getDelay(20), const Duration(seconds: 30));
      expect(strategy.getDelay(1000), const Duration(seconds: 30));
    });
  });

  group('LinearBackoffStrategy', () {
    test('grows linearly and caps at maxDelay', () {
      final strategy = LinearBackoffStrategy();

      expect(strategy.getDelay(0), Duration.zero);
      expect(strategy.getDelay(1), const Duration(milliseconds: 500));
      expect(strategy.getDelay(3), const Duration(milliseconds: 1500));
      expect(strategy.getDelay(1000), const Duration(seconds: 30));
    });
  });

  group('RetryOptions.retryWithResult', () {
    final options = RetryOptions(
      strategy: LinearBackoffStrategy(baseDelay: Duration.zero),
      maxAttempts: 3,
    );

    test('returns immediately on first success with history', () async {
      final result = await options.retryWithResult((attempt) => 'ok');

      expect(result.value, 'ok');
      expect(result.attempts, 1);
      expect(result.attemptHistory.single.succeeded, isTrue);
      expect(result.attemptHistory.single.error, isNull);
    });

    test('retries failures until success and reports every attempt', () async {
      final retries = <int>[];
      final result = await options.retryWithResult(
        (attempt) => attempt < 3 ? throw Exception('fail $attempt') : 'done',
        onRetry: (error, attempt) => retries.add(attempt),
      );

      expect(result.value, 'done');
      expect(result.attempts, 3);
      expect(retries, [1, 2]);
      expect(result.attemptHistory.map((a) => a.succeeded), [false, false, true]);
      expect(result.attemptHistory.first.error, isA<Exception>());
    });

    test('rethrows the last error once attempts are exhausted', () async {
      var calls = 0;

      await expectLater(
        options.retryWithResult<void>((_) {
          calls++;
          throw const FormatException('always');
        }),
        throwsFormatException,
      );
      expect(calls, 3);
    });

    test('rethrows Error subclasses unchanged', () async {
      await expectLater(
        options.retryWithResult<void>((_) => throw StateError('bad state')),
        throwsStateError,
      );
    });

    test('stops immediately when retryIf rejects the error', () async {
      var calls = 0;

      await expectLater(
        options.retryWithResult<void>(
          (_) {
            calls++;
            throw Exception('fatal');
          },
          retryIf: (_) => false,
        ),
        throwsException,
      );
      expect(calls, 1);
    });

    test('treats a timed-out attempt as a failure', () async {
      final timed = RetryOptions(
        strategy: LinearBackoffStrategy(baseDelay: Duration.zero),
        maxAttempts: 2,
        timeoutPerAttempt: const Duration(milliseconds: 10),
      );

      await expectLater(
        timed.retryWithResult<void>((_) => Future<void>.delayed(const Duration(seconds: 1))),
        throwsA(isA<Exception>()),
      );
    });

    test('throws CancelledException when the token is already cancelled', () async {
      final token = CancellationToken()..cancel();

      await expectLater(
        options.retryWithResult((_) => 1, cancellationToken: token),
        throwsA(isA<CancelledException>()),
      );
    });

    test('asserts maxAttempts is positive', () {
      expect(() => RetryOptions(maxAttempts: 0), throwsAssertionError);
    });
  });

  group('CancellationToken', () {
    test('cancel is idempotent and completes the cancelled future', () async {
      final token = CancellationToken();

      expect(token.isCancelled, isFalse);
      token
        ..cancel()
        ..cancel();

      expect(token.isCancelled, isTrue);
      await expectLater(token.cancelled, completes);
      expect(token.throwIfCancelled, throwsA(isA<CancelledException>()));
      expect(CancelledException().toString(), 'Operation was cancelled');
    });

    test('throwIfCancelled does nothing before cancellation', () {
      expect(CancellationToken().throwIfCancelled, returnsNormally);
    });
  });

  group('CircuitBreaker', () {
    test('opens after the failure threshold and closes on success', () {
      final breaker = CircuitBreaker(failureThreshold: 2)..recordFailure();

      expect(breaker.isOpen, isFalse);
      breaker.recordFailure();
      expect(breaker.isOpen, isTrue);
      breaker.recordSuccess();
      expect(breaker.isOpen, isFalse);
    });

    test('resets itself after resetTimeout', () async {
      final breaker = CircuitBreaker(failureThreshold: 1, resetTimeout: const Duration(milliseconds: 20))
        ..recordFailure();
      expect(breaker.isOpen, isTrue);

      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(breaker.isOpen, isFalse);
    });

    test('reset clears the state', () {
      final breaker = CircuitBreaker(failureThreshold: 1)
        ..recordFailure()
        ..reset();

      expect(breaker.isOpen, isFalse);
    });
  });

  group('ResilientRetryOptions', () {
    test('records success and failure on the circuit breaker', () async {
      final breaker = CircuitBreaker(failureThreshold: 1);
      final options = ResilientRetryOptions(
        strategy: LinearBackoffStrategy(baseDelay: Duration.zero),
        maxAttempts: 1,
        circuitBreaker: breaker,
      );

      await expectLater(options.retryWithResult<void>((_) => throw Exception('x')), throwsException);
      expect(breaker.isOpen, isTrue);
    });

    test('fails fast with CircuitBreakerOpenException while open', () async {
      final breaker = CircuitBreaker(failureThreshold: 1)..recordFailure();
      var called = false;
      final options = ResilientRetryOptions(circuitBreaker: breaker);

      await expectLater(
        options.retryWithResult((_) {
          called = true;
          return 1;
        }),
        throwsA(isA<CircuitBreakerOpenException>()),
      );
      expect(called, isFalse);
    });

    test('works without a circuit breaker', () async {
      const options = ResilientRetryOptions(maxAttempts: 1);

      expect((await options.retryWithResult((_) => 7)).value, 7);
    });
  });
}
