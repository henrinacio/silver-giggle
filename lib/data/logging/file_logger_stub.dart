import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/data/logging/console_logger.dart';

AppLogger createPlatformLogger() => const ConsoleLogger();