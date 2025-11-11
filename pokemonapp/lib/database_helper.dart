import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'pokemon.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pokemon.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cards (
        id TEXT PRIMARY KEY,
        name TEXT,
        imageUrl TEXT
      )
    ''');
  }

  Future<void> insertPokemon(Pokemon pokemon) async {
    final db = await instance.database;
    await db.insert('cards', pokemon.toMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Pokemon>> getAllPokemons() async {
    final db = await instance.database;
    final result = await db.query('cards');
    return result.map((map) => Pokemon(
      id: map['id'] as String,
      name: map['name'] as String,
      imageUrl: map['imageUrl'] as String,
    )).toList();
  }
}
