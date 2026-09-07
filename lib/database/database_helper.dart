import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Singleton mikarakara ny fifandraisana amin'ny database SQLite izay
/// mitahiry ny angon-drakitry ny hira rehetra (nalaina avy amin'ny
/// assets/data/hira.json taloha, novaina ho assets/data/hira.db).
///
/// Amin'ny fandefasana voalohany ny app, dia adika (copy) avy anaty
/// assets ilay rakitra hira.db mankany amin'ny lakilasy findrindriky
/// (documents/database) mba ho azo vakiana sy hosoratana (SQLite mila
/// rakitra azo hovana, tsy azo vakiana mivantana avy anaty assets).
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbFileName = 'hira.db';
  static const String _assetDbPath = 'assets/data/hira.db';

  /// Ovaina ity isaky ny miova ny structure na ny encryption ny DB
  /// mba hampidirina ny rakitra vaovao avy anaty assets.
  static const int _dbVersion = 2;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Ny sqflite "an-tsakany" dia mandeha amin'ny Android/iOS ihany.
    // Amin'ny Windows/Linux/macOS (desktop) dia ilaina ny FFI factory.
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final databasesPath = await databaseFactory.getDatabasesPath();
    final dbPath = join(databasesPath, _dbFileName);

    final alreadyExists = await databaseFactory.databaseExists(dbPath);
    if (!alreadyExists) {
      await _copyDatabaseFromAssets(dbPath);
    } else {
      // Jereo raha mila havaozina (version vaovao na encryption vaovao)
      final needsUpdate = await _needsAssetUpdate(dbPath);
      if (needsUpdate) {
        await databaseFactory.deleteDatabase(dbPath);
        await _copyDatabaseFromAssets(dbPath);
      }
    }

    return databaseFactory.openDatabase(dbPath);
  }

  /// Mijery raha efa misy version marker na raha tsy mifanaraka ny DB.
  /// Raha tsy misy ny tabilao meta na tsy mitovy ny version dia havaozina.
  Future<bool> _needsAssetUpdate(String dbPath) async {
    try {
      final db = await databaseFactory.openDatabase(dbPath);
      final result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='db_meta'",
      );
      if (result.isEmpty) {
        await db.close();
        return true; // tsy misy meta → tsy voa-encrypt na version taloha
      }
      final versionRows = await db.query('db_meta', where: "key = 'version'");
      await db.close();
      if (versionRows.isEmpty) return true;
      final stored = int.tryParse(versionRows.first['value'] as String? ?? '') ?? 0;
      return stored < _dbVersion;
    } catch (_) {
      return true;
    }
  }

  Future<void> _copyDatabaseFromAssets(String dbPath) async {
    await Directory(dirname(dbPath)).create(recursive: true);
    final data = await rootBundle.load(_assetDbPath);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await File(dbPath).writeAsBytes(bytes, flush: true);

    // Ampiana meta table mba hanaraha-maso ny version
    final db = await databaseFactory.openDatabase(dbPath);
    await db.execute('''
      CREATE TABLE IF NOT EXISTS db_meta (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
    await db.insert(
      'db_meta',
      {'key': 'version', 'value': '$_dbVersion'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await db.close();
  }

  /// Mamerina ny database ho toy ny tamin'ny voalohany (manala ny hira
  /// tiana rehetra koa). Tsy misy ilàna azy amin'ny fampiasana andavanandro,
  /// fa mety mahasoa amin'ny fitsapana (debug) na fanadiovana.
  Future<void> resetToDefault() async {
    final db = await database;
    final dbPath = db.path;
    await db.close();
    _database = null;

    final file = File(dbPath);
    if (await file.exists()) {
      await file.delete();
    }
    // _database dia navela ho null: hisokatra indray amin'ny fomba "lazy"
    // (miaraka amin'ny kopia vaovao avy anaty assets) amin'ny fiantsoana
    // manaraka ny `database` getter.
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
