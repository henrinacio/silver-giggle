import 'package:sqflite/sqflite.dart';
import 'package:vehicle_management/core/entities/brand.dart';
import 'package:vehicle_management/core/enums/business_error_code.dart';
import 'package:vehicle_management/core/exceptions/business_exception.dart';
import 'package:vehicle_management/core/repositories/brand_repository.dart';
import 'package:vehicle_management/data/database/app_database.dart';

class SqliteBrandRepository implements BrandRepository {
  SqliteBrandRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  @override
  Future<Brand> add(Brand brand) async {
    final Database db = await _appDatabase.database;

    try {
      final int id = await db.insert('brand', {'name': brand.name});

      return brand.copyWith(id: id);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(error);
    }
  }

  @override
  Future<bool> update(Brand brand) async {
    final Database db = await _appDatabase.database;

    try {
      final int rows = await db.update(
        'brand',
        {'name': brand.name},
        where: 'id = ?',
        whereArgs: [brand.id],
      );

      return rows > 0;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(error);
    }
  }

  @override
  Future<bool> delete(int id) async {
    final Database db = await _appDatabase.database;

    try {
      final int rows = await db.delete(
        'brand',
        where: 'id = ?',
        whereArgs: [id],
      );

      return rows > 0;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(error);
    }
  }

  @override
  Future<Brand?> getById(int id) async {
    final Database db = await _appDatabase.database;

    final List<Map<String, Object?>> rows = await db.query(
      'brand',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    return rows.isEmpty ? null : _mapRowToBrand(rows.first);
  }

  @override
  Future<List<Brand>> getAll() async {
    final Database db = await _appDatabase.database;

    final List<Map<String, Object?>> rows = await db.query(
      'brand',
      orderBy: 'name COLLATE NOCASE',
    );

    return rows.map(_mapRowToBrand).toList();
  }

  Brand _mapRowToBrand(Map<String, Object?> row) {
    return Brand(
      id: row['id'] as int,
      name: row['name'] as String,
    );
  }

  BusinessException _mapDatabaseException(DatabaseException error) {
    final String text = error.toString();

    final (BusinessErrorCode code, String message) = switch (text) {
      _ when text.contains('ck_brand_name_not_blank') ||
          text.contains('NOT NULL constraint failed: brand.name') =>
        (BusinessErrorCode.brandNameRequired, 'Brand name is required.'),
      _ when text.contains('ck_brand_name_length') =>
        (BusinessErrorCode.brandNameTooLong, 'Brand name is too long (maximum 100 characters).'),
      _ when text.contains('UNIQUE constraint failed') =>
        (BusinessErrorCode.brandNameDuplicate, 'A brand with this name already exists.'),
      _ when text.contains('FOREIGN KEY constraint failed') =>
        (BusinessErrorCode.brandInUse, 'This brand is linked to vehicles and cannot be deleted.'),
      _ => (BusinessErrorCode.unknown, 'A database error occurred. Please try again.'),
    };

    return BusinessException(code, message, cause: error);
  }
}