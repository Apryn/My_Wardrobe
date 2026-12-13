import 'dart:developer' as developer;
import 'package:logging/logging.dart';

class AppLogger {
  AppLogger._();

  static final Logger _root = Logger('MyWardrobe');
  static bool _initialized = false;

  static void initialize({Level level = Level.INFO}) {
    if (_initialized) return;
    _initialized = true;
    Logger.root.level = level;
    Logger.root.onRecord.listen((record) {
      developer.log(
        '[${record.level.name}] ${record.loggerName}: ${record.message}',
        time: record.time,
        level: record.level.value,
        name: record.loggerName,
        error: record.error,
        stackTrace: record.stackTrace,
      );
    });
  }

  static Logger scoped(String name) => Logger('MyWardrobe.$name');

  static void info(String message) => _root.info(message);

  static void warning(String message,
          [Object? error, StackTrace? stackTrace]) =>
      _root.warning(message, error, stackTrace);

  static void error(String message, [Object? error, StackTrace? stackTrace]) =>
      _root.severe(message, error, stackTrace);
}
