import 'package:flutter/material.dart';

import 'package:work_helper/core/core.dart';

final class WorkHelperApp extends StatelessWidget {
  const WorkHelperApp({super.key, required this.router});

  final AppRouter router;

  @override
  Widget build(BuildContext context) {
    final logger = sl<AppLogger>();
    return MaterialApp.router(
      title: 'Work Helper',
      theme: WorkTheme.light(),
      routerConfig: router.config(
        navigatorObservers: () => [AppRouteObserver(logger)],
      ),
    );
  }
}

