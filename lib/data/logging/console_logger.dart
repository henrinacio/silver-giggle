import 'package:flutter/foundation.dart' show debugPrint;
import 'package:vehicle_management/core/logging/app_logger.dart';

class ConsoleLogger implements AppLogger {
  const ConsoleLogger();

  @override
  void info(String message) => debugPrint('[INFO] $message');

  @override
  void warning(String message) => debugPrint('[WARN] $message');

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    debugPrint('[ERROR] $message');

    if (error != null) {
      debugPrint('  $error');
    }

    if (stackTrace != null) {
      debugPrint('  $stackTrace');
    }
  }
}