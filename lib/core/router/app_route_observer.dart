import 'package:api_pocket/core/utils/app_logger.dart';
import 'package:flutter/widgets.dart';

/// Logs all navigation lifecycle events from [GoRouter] to the terminal.
class AppRouteObserver extends NavigatorObserver {
  AppRouteObserver(this._logger);

  final AppLogger _logger;

  String? _describeRoute(Route<dynamic>? route) {
    if (route == null) return null;
    final name = route.settings.name;
    if (name != null && name.isNotEmpty) {
      return name;
    }
    return route.runtimeType.toString();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _logger.logNavigation(
      action: 'PUSH',
      routeName: _describeRoute(route),
      previousRouteName: _describeRoute(previousRoute),
      arguments: route.settings.arguments,
    );
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _logger.logNavigation(
      action: 'POP',
      routeName: _describeRoute(previousRoute),
      previousRouteName: _describeRoute(route),
    );
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _logger.logNavigation(
      action: 'REPLACE',
      routeName: _describeRoute(newRoute),
      previousRouteName: _describeRoute(oldRoute),
      arguments: newRoute?.settings.arguments,
    );
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didRemove(route, previousRoute);
    _logger.logNavigation(
      action: 'REMOVE',
      routeName: _describeRoute(previousRoute),
      previousRouteName: _describeRoute(route),
    );
  }
}
