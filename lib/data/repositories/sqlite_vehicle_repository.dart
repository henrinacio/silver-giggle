import 'package:sqflite/sqflite.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/entities/car.dart';
import 'package:vehicle_management/core/entities/motorcycle.dart';
import 'package:vehicle_management/core/entities/truck.dart';
import 'package:vehicle_management/core/entities/vehicle.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/enums/vehicle_type.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/vehicle_repository.dart';
import 'package:vehicle_management/data/database/app_database.dart';

class SqliteVehicleRepository implements VehicleRepository {
  SqliteVehicleRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  static const String _selectQuery = '''
    SELECT v.id, v.brand_id, v.model, v.year, v.license_plate, v.type,
           v.doors, v.engine_capacity, v.load_capacity,
           b.name AS brand_name
    FROM vehicle v
    INNER JOIN brand b ON b.id = v.brand_id
  ''';

  @override
  Future<Vehicle> add(Vehicle vehicle) async {
    final Database db = await _appDatabase.database;

    try {
      final int id = await db.insert('vehicle', _toRow(vehicle));

      return _withId(vehicle, id);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(error, isInsertOrUpdate: true);
    }
  }

  @override
  Future<bool> update(Vehicle vehicle) async {
    final Database db = await _appDatabase.database;

    try {
      final int rows = await db.update(
        'vehicle',
        _toRow(vehicle),
        where: 'id = ?',
        whereArgs: [vehicle.id],
      );

      return rows > 0;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(error, isInsertOrUpdate: true);
    }
  }

  @override
  Future<bool> delete(int id) async {
    final Database db = await _appDatabase.database;

    final int rows = await db.delete(
      'vehicle',
      where: 'id = ?',
      whereArgs: [id],
    );

    return rows > 0;
  }

  @override
  Future<Vehicle?> getById(int id) async {
    final Database db = await _appDatabase.database;

    final List<Map<String, Object?>> rows = await db.rawQuery(
      '$_selectQuery WHERE v.id = ?',
      [id],
    );

    return rows.isEmpty ? null : _mapRowToVehicle(rows.first);
  }

  @override
  Future<List<Vehicle>> search(String? term) async {
    final Database db = await _appDatabase.database;
    final String trimmed = (term ?? '').trim();

    if (trimmed.isEmpty) {
      final rows = await db.rawQuery('$_selectQuery ORDER BY v.id DESC');

      return rows.map(_mapRowToVehicle).toList();
    }

    final String modelPattern = '%${_escapeLike(trimmed)}%';

    final String licensePlateTerm = trimmed.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

    final List<Map<String, Object?>> rows;

    if (licensePlateTerm.isEmpty) {
      rows = await db.rawQuery(
        '$_selectQuery '
        "WHERE v.model LIKE ? ESCAPE '\\' "
        'ORDER BY v.id DESC',
        [modelPattern],
      );
    } else {
      rows = await db.rawQuery(
        '$_selectQuery '
        "WHERE v.model LIKE ? ESCAPE '\\' "
        "OR v.license_plate LIKE ? ESCAPE '\\' "
        'ORDER BY v.id DESC',
        [modelPattern, '%${_escapeLike(licensePlateTerm)}%'],
      );
    }

    return rows.map(_mapRowToVehicle).toList();
  }

  String _escapeLike(String value) {
    return value
        .replaceAll('\\', '\\\\')
        .replaceAll('%', '\\%')
        .replaceAll('_', '\\_');
  }

  Map<String, Object?> _toRow(Vehicle vehicle) {
    return {
      'brand_id': vehicle.brandId,
      'model': vehicle.model,
      'year': vehicle.year,
      'license_plate': vehicle.licensePlate,
      'type': vehicle.type.name,
      'doors': vehicle is Car ? vehicle.doors : null,
      'engine_capacity': vehicle is Motorcycle ? vehicle.engineCapacity : null,
      'load_capacity': vehicle is Truck ? vehicle.loadCapacity : null,
    };
  }

  Vehicle _withId(Vehicle vehicle, int id) {
    return switch (vehicle) {
      Car() => vehicle.copyWith(id: id),
      Motorcycle() => vehicle.copyWith(id: id),
      Truck() => vehicle.copyWith(id: id),
      _ => throw StateError('Unsupported vehicle type: ${vehicle.runtimeType}'),
    };
  }

  Vehicle _mapRowToVehicle(Map<String, Object?> row) {
    final VehicleType type = VehicleType.values.byName(row['type'] as String);
    final int id = row['id'] as int;
    final int brandId = row['brand_id'] as int;
    final String model = row['model'] as String;
    final int year = row['year'] as int;
    final String licensePlate = row['license_plate'] as String;
    final Brand brand = Brand(id: brandId, name: row['brand_name'] as String);

    return switch (type) {
      VehicleType.car => Car(
          id: id,
          brandId: brandId,
          brand: brand,
          model: model,
          year: year,
          licensePlate: licensePlate,
          doors: row['doors'] as int,
        ),
      VehicleType.motorcycle => Motorcycle(
          id: id,
          brandId: brandId,
          brand: brand,
          model: model,
          year: year,
          licensePlate: licensePlate,
          engineCapacity: row['engine_capacity'] as int,
        ),
      VehicleType.truck => Truck(
          id: id,
          brandId: brandId,
          brand: brand,
          model: model,
          year: year,
          licensePlate: licensePlate,
          loadCapacity: (row['load_capacity'] as num).toDouble(),
        ),
    };
  }

  BusinessException _mapDatabaseException(
    DatabaseException error, {
    required bool isInsertOrUpdate,
  }) {
    final String text = error.toString();

    final (BusinessErrorCode code, String message) = switch (text) {
      _ when text.contains('year_out_of_range') => (
          BusinessErrorCode.vehicleYearOutOfRange,
          'Year must be between 1950 and the current year.',
        ),
      _ when text.contains('ck_vehicle_license_plate_format') => (
          BusinessErrorCode.vehicleLicensePlateInvalidFormat,
          'License plate must follow the format ABC1234 or ABC1D23.',
        ),
      _ when text.contains('ck_vehicle_model_not_blank') ||
          text.contains('NOT NULL constraint failed: vehicle.model') => (
          BusinessErrorCode.vehicleModelRequired,
          'Model is required.',
        ),
      _ when text.contains('NOT NULL constraint failed: vehicle.license_plate') => (
          BusinessErrorCode.vehicleLicensePlateRequired,
          'License plate is required.',
        ),
      _ when text.contains('ck_vehicle_model_length') => (
          BusinessErrorCode.textTooLong,
          'Model is too long (maximum 100 characters).',
        ),
      _ when text.contains('ck_vehicle_type') => (
          BusinessErrorCode.vehicleTypeInvalid,
          'Invalid vehicle type.',
        ),
      _ when text.contains('ck_vehicle_doors') => (
          BusinessErrorCode.vehicleDoorsInvalid,
          'Number of doors is required for cars and must be greater than zero.',
        ),
      _ when text.contains('ck_vehicle_engine_capacity') => (
          BusinessErrorCode.vehicleEngineCapacityInvalid,
          'Engine capacity is required for motorcycles and must be greater than zero.',
        ),
      _ when text.contains('ck_vehicle_load_capacity') => (
          BusinessErrorCode.vehicleLoadCapacityInvalid,
          'Load capacity is required for trucks and must be greater than zero.',
        ),
      _ when text.contains('UNIQUE constraint failed: vehicle.license_plate') => (
          BusinessErrorCode.vehicleLicensePlateDuplicate,
          'A vehicle with this license plate already exists.',
        ),
      _ when text.contains('NOT NULL constraint failed: vehicle.brand_id') => (
          BusinessErrorCode.vehicleBrandRequired,
          'Brand is required.',
        ),
      _ when text.contains('FOREIGN KEY constraint failed') => (BusinessErrorCode.vehicleBrandNotFound, 'The selected brand does not exist.'),
      _ => (
          BusinessErrorCode.unknown,
          'A database error occurred. Please try again.',
        ),
    };

    return BusinessException(code, message, cause: error);
  }
}