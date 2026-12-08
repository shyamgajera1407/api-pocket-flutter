import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_route_observer.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/features/history/history.dart';
import 'package:api_pocket/features/home/home.dart';
import 'package:api_pocket/features/request_builder/request_builder.dart';
import 'package:api_pocket/features/response_viewer/response_viewer.dart';
import 'package:api_pocket/features/settings/settings.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation.dart';
import 'package:api_pocket/shared/widgets/navigation/app_bottom_navigation_shell.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Named route path constants for API Pocket.
abstract final class AppRoutes {
  static const String home = '/';
  static const String requestBuilder = '/request';
  static const String requestHistory = '/request/history';
  static const String responseViewer = '/response';
  static const String history = '/history';
  static const String settings = '/settings';
  static const String apiTokens = '/settings/tokens';
  static const String appGuide = '/settings/guide';
}

/// Central GoRouter configuration with terminal navigation logging.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [AppRouteObserver(sl<AppLogger>())],
    routes: [
      ShellRoute(
        observers: [AppRouteObserver(sl<AppLogger>())],
        builder: (context, state, child) {
          final selectedIndex = switch (state.uri.path) {
            AppRoutes.history => 1,
            AppRoutes.settings => 2,
            _ => 0,
          };
          return AppBottomNavigationShell(
            selectedIndex: selectedIndex,
            routerChild: child,
            onDestinationChanged: (index) {
              AppBottomNavigation.navigateToTab(
                context,
                index,
                currentIndex: selectedIndex,
              );
            },
            pages: const [
              HomePage(showBottomNavigation: false),
              HistoryPage(showBottomNavigation: false),
              SettingsPage(showBottomNavigation: false),
            ],
          );
        },
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: AppRoutes.history,
            name: 'history',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: 'settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SizedBox.shrink()),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.requestBuilder,
        name: 'requestBuilder',
        builder: (context, state) {
          final extra = state.extra;
          return RequestBuilderPage(
            initialMethod: extra is HttpMethodType ? extra : null,
            initialRequest: extra is RequestModel ? extra : null,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.requestHistory,
        name: 'requestHistory',
        builder: (context, state) =>
            const HistoryPage(showBottomNavigation: false),
      ),
      GoRoute(
        path: AppRoutes.responseViewer,
        name: 'responseViewer',
        builder: (context, state) {
          final extra = state.extra;
          final ResponseViewerArgs? args;
          if (extra is ResponseViewerArgs) {
            args = extra;
          } else if (extra is RequestModel) {
            args = ResponseViewerArgs(request: extra);
          } else {
            args = null;
          }
          return ResponseViewerPage(args: args);
        },
      ),
      GoRoute(
        path: AppRoutes.apiTokens,
        name: 'apiTokens',
        builder: (context, state) => const ApiTokensPage(),
      ),
      GoRoute(
        path: AppRoutes.appGuide,
        name: 'appGuide',
        builder: (context, state) => const AppGuidePage(),
      ),
    ],
  );
}
