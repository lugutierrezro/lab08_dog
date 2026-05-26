import '../../domain/models/dog.dart';
import '../../domain/ports/dog_repository.dart';
import '../database/database_singleton.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteDogRepository implements DogRepository {
  final DatabaseSingleton _dbSingleton = DatabaseSingleton.instance;

  @override
  Future<void> insert(Dog dog) async {
    final db = await _dbSingleton.database;
    await db.insert(
      'dogs',
      dog.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<Dog>> getAll() async {
    final db = await _dbSingleton.database;
    final List<Map<String, dynamic>> maps = await db.query('dogs');
    return maps.map((map) => Dog.fromMap(map)).toList();
  }

  @override
  Future<void> update(Dog dog) async {
    final db = await _dbSingleton.database;
    await db.update(
      'dogs',
      dog.toMap(),
      where: 'id = ?',
      whereArgs: [dog.id],
    );
  }

  @override
  Future<void> delete(int id) async {
    final db = await _dbSingleton.database;
    await db.delete(
      'dogs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
