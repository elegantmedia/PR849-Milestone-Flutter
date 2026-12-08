import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/auth/model/user.dart';

import '../../helpers/test_data.dart';

void main() {
  group('Session.fromJson', () {
    test('parses every field', () {
      final session = Session.fromJson(testSessionJson);

      expect(session.userId, testUuid);
      expect(session.accessToken, testToken);
      expect(session.createdAt, DateTime.parse('2026-01-06T12:00:00.000'));
      expect(session.isEmailVerified, isTrue);
      expect(session.isProfileCompleted, isTrue);
    });

    test('falls back to safe defaults for an empty map', () {
      final before = DateTime.now();
      final session = Session.fromJson(const {});

      expect(session.userId, '');
      expect(session.accessToken, '');
      expect(session.isEmailVerified, isFalse);
      expect(session.isProfileCompleted, isFalse);
      expect(session.createdAt.isBefore(before), isFalse);
    });

    test('uses the current time for an unparseable date', () {
      final session = Session.fromJson(const {'created_at': 'not-a-date'});

      expect(session.createdAt.difference(DateTime.now()).inSeconds.abs(), lessThan(5));
    });
  });

  group('Session', () {
    test('toJson round-trips through fromJson', () {
      final session = Session.fromJson(testSessionJson);

      expect(Session.fromJson(session.toJson()).toJson(), session.toJson());
    });

    test('flags default to false', () {
      final session = Session(userId: 'u', accessToken: 't', createdAt: DateTime(2026));

      expect(session.isEmailVerified, isFalse);
      expect(session.isProfileCompleted, isFalse);
    });

    test('syncPreserveAccessToken keeps the current token and adopts the other fields', () {
      final current = Session(userId: 'old', accessToken: 'keep-me', createdAt: DateTime(2020));
      final incoming = Session.fromJson(testSessionJson);

      final merged = current.syncPreserveAccessToken(incoming);

      expect(merged.accessToken, 'keep-me');
      expect(merged.userId, testUuid);
      expect(merged.createdAt, incoming.createdAt);
      expect(merged.isEmailVerified, isTrue);
      expect(merged.isProfileCompleted, isTrue);
    });

    test('toString names the session', () {
      expect(Session.fromJson(testSessionJson).toString(), startsWith('Session('));
    });
  });
}
