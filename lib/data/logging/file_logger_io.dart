import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/data/logging/console_logger.dart';

AppLogger createPlatformLogger() => FileLogger();

class FileLogger implements AppLogger {
  FileLogger();

  final ConsoleLogger _console = const ConsoleLogger();
  File? _file;
  String? _fileDay;

  @override
  void info(String message) => _write('INFO', message);

  @override
  void warning(String message) => _write('WARN', message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    final StringBuffer buffer = StringBuffer(message);

    if (error != null) {
      buffer.write('\n  $error');
    }

    if (stackTrace != null) {
      buffer.write('\n  $stackTrace');
    }

    _write('ERROR', buffer.toString());
  }

  void _write(String level, String message) {
    _console.info('[$level] $message');
    _append('${DateTime.now().toIso8601String()} [$level] $message\n');
  }

  Future<void> _append(String line) async {
    try {
      final DateTime now = DateTime.now();
      final String day = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';

      if (_file == null || _fileDay != day) {
        final Directory dir = await getApplicationDocumentsDirectory();
        _file = File(p.join(dir.path, 'logs', 'log-$day.txt'));
        await _file!.parent.create(recursive: true);
        _fileDay = day;
      }

      await _file!.writeAsString(line, mode: FileMode.append);
    } catch (_) {}
  }
}