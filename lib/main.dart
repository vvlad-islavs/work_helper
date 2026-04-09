import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'package:work_helper/app.dart';
import 'package:work_helper/core/core.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await setupServiceLocator();

      final logger = sl<AppLogger>();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        logger.error(
          'flutter.error',
          error: details.exception,
          stackTrace: details.stack,
          data: {'library': details.library, 'context': details.context?.toDescription()},
        );
      };

      PlatformDispatcher.instance.onError = (error, stackTrace) {
        logger.error('platform.error', error: error, stackTrace: stackTrace);
        return true;
      };

      runApp(WorkHelperApp(router: sl<AppRouter>()));
    },
    (error, st) {
      final logger = sl.isRegistered<AppLogger>() ? sl<AppLogger>() : const DevAppLogger();
      logger.error('zone.error', error: error, stackTrace: st);
    },
  );
}
