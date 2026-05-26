import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseSingleton {
  static final DatabaseSingleton instance = DatabaseSingleton._init();
  static Database? _database;

  DatabaseSingleton._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('doggie_database.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Inicialización de FFI para plataformas de escritorio (Windows/Linux)
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    
    String path;
    if (Platform.isWindows) {
      // Usar variable de entorno de Windows para evitar dependencias nativas de C++ (como path_provider)
      // Esto elimina el requerimiento de Developer Mode en Windows para compilar.
      final appData = Platform.environment['APPDATA'] ?? Platform.environment['USERPROFILE'] ?? '.';
      final dbFolder = Directory(join(appData, 'lab_08_dog', 'databases'));
      if (!await dbFolder.exists()) {
        await dbFolder.create(recursive: true);
      }
      path = join(dbFolder.path, filePath);
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, filePath);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute(
      'CREATE TABLE dogs(id INTEGER PRIMARY KEY, name TEXT, age INTEGER)',
    );
  }
}
