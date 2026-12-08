import 'package:flutter_test/flutter_test.dart';
import 'package:milestone/utils/pages.dart';

void main() {
  group('Pages.toPath', () {
    test('builds a root path from the enum name', () {
      expect(Pages.home.toPath(), '/home');
      expect(Pages.splash.toPath(), '/splash');
    });

    test('adds a prefix, with or without a leading slash', () {
      expect(Pages.profile.toPath(pathPrefix: 'more'), '/more/profile');
      expect(Pages.profile.toPath(pathPrefix: '/more'), '/more/profile');
    });

    test('ignores an empty prefix and empty path param', () {
      expect(Pages.home.toPath(pathPrefix: '', pathParam: ''), '/home');
    });

    test('appends a path parameter, normalising the colon', () {
      expect(Pages.taskDetails.toPath(pathParam: 'id'), '/taskdetails/:id');
      expect(Pages.taskDetails.toPath(pathParam: ':id'), '/taskdetails/:id');
    });

    test('sub routes drop the leading slash', () {
      expect(Pages.settings.toPath(isSubRoute: true), 'settings');
      expect(Pages.settings.toPath(isSubRoute: true, pathPrefix: 'more'), 'more/settings');
    });
  });

  group('Pages.toPathName', () {
    test('returns an upper-case constant name', () {
      expect(Pages.home.toPathName(), 'HOME');
      expect(Pages.signIn.toPathName(), isNot(contains(RegExp('[a-z]'))));
    });

    test('is unique for every page', () {
      final names = Pages.values.map((p) => p.toPathName());

      expect(names.toSet(), hasLength(Pages.values.length));
    });
  });
}
