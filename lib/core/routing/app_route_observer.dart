import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import 'package:work_helper/core/core.dart';

final class AppRouteObserver extends AutoRouterObserver {
  AppRouteObserver(this._logger);

  final AppLogger _logger;

  @override
  void didPush(Route route, Route? previousRoute) {
    _logger.info('route.push', data: {'to': route.settings.name, 'from': previousRoute?.settings.name});
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _logger.info('route.pop', data: {'from': route.settings.name, 'to': previousRoute?.settings.name});
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _logger.info('route.replace', data: {'to': newRoute?.settings.name, 'from': oldRoute?.settings.name});
  }
}

