import 'package:vehicle_management/core/logging/app_logger.dart';

import 'file_logger_stub.dart'
    if (dart.library.io) 'file_logger_io.dart' as platform;

AppLogger createAppLogger() => platform.createPlatformLogger();