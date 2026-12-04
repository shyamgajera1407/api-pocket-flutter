import 'package:api_pocket/core/router/app_route_observer.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:logger/logger.dart';
import 'package:mocktail/mocktail.dart';

class MockLogger extends Mock implements Logger {}

class MockAppLogger extends Mock implements AppLogger {}

void main() {
  group('AppLogger', () {
    late MockLogger rawLogger;
    late AppLogger appLogger;

    setUp(() {
      rawLogger = MockLogger();
      appLogger = AppLogger(rawLogger);
    });

    test(
      'redacts sensitive HTTP headers while preserving non-sensitive headers',
      () {
        appLogger.logHttpResponse(
          method: 'get',
          uri: Uri.parse('https://api.example.com/users'),
          statusCode: 200,
          durationMs: 42,
          bodyBytes: 128,
          headers: const {
            'Authorization': 'Bearer super-secret-token',
            'Proxy-Authorization': 'Basic abc123',
            'Cookie': 'session=xyz',
            'Set-Cookie': 'sid=999; HttpOnly',
            'X-API-Key': 'key-12345',
            'Content-Type': 'application/json',
          },
        );

        final captured =
            verify(() => rawLogger.i(captureAny())).captured.single as String;
        expect(
          captured,
          contains('[HTTP] GET https://api.example.com/users -> 200'),
        );
        expect(captured, contains('Authorization: ***'));
        expect(captured, contains('Proxy-Authorization: ***'));
        expect(captured, contains('Cookie: ***'));
        expect(captured, contains('Set-Cookie: ***'));
        expect(captured, contains('X-API-Key: ***'));
        expect(captured, contains('Content-Type: application/json'));
        expect(captured, isNot(contains('super-secret-token')));
        expect(captured, isNot(contains('abc123')));
        expect(captured, isNot(contains('session=xyz')));
        expect(captured, isNot(contains('sid=999')));
        expect(captured, isNot(contains('key-12345')));
      },
    );

    test('uses warning level for 4xx and error level for 5xx responses', () {
      appLogger.logHttpResponse(
        method: 'post',
        uri: Uri.parse('https://api.example.com/items'),
        statusCode: 404,
        durationMs: 12,
        bodyBytes: 24,
      );
      verify(() => rawLogger.w(any())).called(1);

      appLogger.logHttpResponse(
        method: 'post',
        uri: Uri.parse('https://api.example.com/items'),
        statusCode: 503,
        durationMs: 99,
        bodyBytes: 64,
      );
      verify(() => rawLogger.e(any())).called(1);
    });
  });

  group('AppRouteObserver', () {
    late MockAppLogger appLogger;
    late AppRouteObserver observer;

    setUp(() {
      appLogger = MockAppLogger();
      observer = AppRouteObserver(appLogger);
    });

    Route<void> makeRoute(String name, {Object? arguments}) {
      return MaterialPageRoute<void>(
        settings: RouteSettings(name: name, arguments: arguments),
        builder: (_) => const SizedBox.shrink(),
      );
    }

    test(
      'logs route transitions without forwarding sensitive route arguments',
      () {
        final homeRoute = makeRoute('/home');
        final responseRoute = makeRoute(
          '/response',
          arguments: const {'Authorization': 'Bearer secret-do-not-log'},
        );
        final settingsRoute = makeRoute('/settings');

        observer.didPush(responseRoute, homeRoute);
        verify(
          () => appLogger.logNavigation(
            action: 'PUSH',
            routeName: '/response',
            previousRouteName: '/home',
            arguments: null,
          ),
        ).called(1);

        observer.didPop(responseRoute, homeRoute);
        verify(
          () => appLogger.logNavigation(
            action: 'POP',
            routeName: '/home',
            previousRouteName: '/response',
            arguments: null,
          ),
        ).called(1);

        observer.didReplace(newRoute: settingsRoute, oldRoute: homeRoute);
        verify(
          () => appLogger.logNavigation(
            action: 'REPLACE',
            routeName: '/settings',
            previousRouteName: '/home',
            arguments: null,
          ),
        ).called(1);

        observer.didRemove(responseRoute, homeRoute);
        verify(
          () => appLogger.logNavigation(
            action: 'REMOVE',
            routeName: '/home',
            previousRouteName: '/response',
            arguments: null,
          ),
        ).called(1);
      },
    );
  });
}
