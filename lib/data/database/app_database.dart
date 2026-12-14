import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class AppDatabase {
  AppDatabase();

  static const String _fileName = 'vehicle_management.db';
  static const String _scriptAsset = 'database/create_database.sql';
  static const String _statementSeparator = '-- statement-separator';

  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final DatabaseFactory factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;

    final String path = kIsWeb
        ? _fileName
        : p.join(await factory.getDatabasesPath(), _fileName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: _onConfigure,
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    final String script = await rootBundle.loadString(_scriptAsset);

    final List<String> statements = script
        .split(_statementSeparator)
        .map((statement) => statement.trim())
        .where((statement) => statement.isNotEmpty)
        .toList();

    await db.transaction((transaction) async {
      for (final String statement in statements) {
        await transaction.execute(statement);
      }
    });
  }

  Future<void> close() async {
    final Future<Database>? pending = _database;
    if (pending != null) {
      await (await pending).close();
      _database = null;
    }
  }
}