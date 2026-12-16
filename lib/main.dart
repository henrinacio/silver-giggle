import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:vehicle_management/core/logging/app_logger.dart';
import 'package:vehicle_management/core/services/brand_service.dart';
import 'package:vehicle_management/core/services/vehicle_service.dart';
import 'package:vehicle_management/data/database/app_database.dart';
import 'package:vehicle_management/data/logging/app_logger_factory.dart';
import 'package:vehicle_management/data/repositories/sqlite_brand_repository.dart';
import 'package:vehicle_management/data/repositories/sqlite_vehicle_repository.dart';
import 'package:vehicle_management/ui/screens/home_screen.dart';
import 'package:vehicle_management/ui/state/brands_controller.dart';
import 'package:vehicle_management/ui/state/theme_controller.dart';
import 'package:vehicle_management/ui/state/vehicles_controller.dart';
import 'package:vehicle_management/ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final AppLogger logger = createAppLogger();

  FlutterError.onError = (FlutterErrorDetails details) {
    logger.error(
      'Unhandled Flutter error',
      error: details.exception,
      stackTrace: details.stack,
    );
  };

  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    logger.error('Unhandled async error', error: error, stackTrace: stack);
    return true;
  };

  try {
    final AppDatabase appDatabase = AppDatabase();
    await appDatabase.database;

    final BrandService brandService = BrandService(SqliteBrandRepository(appDatabase));
    final VehicleService vehicleService = VehicleService(SqliteVehicleRepository(appDatabase));

    logger.info('Application started');

    runApp(
      MultiProvider(
        providers: [
          Provider<AppLogger>.value(value: logger),
          Provider<BrandService>.value(value: brandService),
          Provider<VehicleService>.value(value: vehicleService),
          ChangeNotifierProvider<BrandsController>(
            create: (_) => BrandsController(brandService, logger)..load(),
          ),
          ChangeNotifierProvider<VehiclesController>(
            create: (_) => VehiclesController(vehicleService, logger)..load(),
          ),
          ChangeNotifierProvider<ThemeController>(
            create: (_) => ThemeController()
          ),
        ],
        child: const App(),
      ),
    );
  } catch (error, stackTrace) {
    logger.error('Application failed to start', error: error, stackTrace: stackTrace);
    runApp(const StartupErrorApp());
  }
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerenciamento de Veículos',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: context.watch<ThemeController>().mode,
      home: const HomeScreen(),
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Não foi possível iniciar o aplicativo.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
