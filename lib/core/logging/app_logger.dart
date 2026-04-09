import 'dart:developer' as dev;

abstract interface class AppLogger {
  void info(String message, {Object? data});
  void warn(String message, {Object? data});
  void error(String message, {Object? error, StackTrace? stackTrace, Object? data});
}

final class DevAppLogger implements AppLogger {
  const DevAppLogger();

  @override
  void info(String message, {Object? data}) {
    dev.log(message, name: 'WorkHelper', level: 800, error: data);
  }

  @override
  void warn(String message, {Object? data}) {
    dev.log(message, name: 'WorkHelper', level: 900, error: data);
  }

  @override
  void error(String message, {Object? error, StackTrace? stackTrace, Object? data}) {
    dev.log(
      message,
      name: 'WorkHelper',
      level: 1000,
      error: error ?? data,
      stackTrace: stackTrace,
    );
  }
}

