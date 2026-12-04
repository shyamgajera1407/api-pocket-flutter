import 'package:api_pocket/core/constants/app_strings.dart';
import 'package:api_pocket/core/di/service_locator.dart';
import 'package:api_pocket/core/router/app_route_observer.dart';
import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:api_pocket/data/models/request/http_method_type.dart';
import 'package:api_pocket/data/models/request/request_model.dart';
import 'package:api_pocket/features/history/history.dart';
import 'package:api_pocket/features/home/home.dart';
import 'package:api_pocket/features/request_builder/request_builder.dart';
import 'package:api_pocket/features/response_viewer/response_viewer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Named route path constants for API Pocket.
abstract final class AppRoutes {
  static const String home = '/';
  static const String requestBuilder = '/request';
  static const String responseViewer = '/response';
  static const String history = '/history';
  static const String settings = '/settings';
}

/// Central GoRouter configuration with terminal navigation logging.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.home,
    observers: [AppRouteObserver(sl<AppLogger>())],
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomePage(),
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
        path: AppRoutes.history,
        name: 'history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const _PlaceholderScreen(
          title: AppStrings.settingsTitle,
          subtitle: AppStrings.placeholderRouteSubtitle,
        ),
      ),
    ],
  );
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
      ),
    );
  }
}
