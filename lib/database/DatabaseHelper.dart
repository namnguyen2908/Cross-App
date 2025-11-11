import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/Hike.dart';

class DatabaseHelper {

  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('hikes.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hikes(
        hikeId INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        parking TEXT NOT NULL,
        length REAL NOT NULL,
        difficulty TEXT NOT NULL,
        description TEXT NOT NULL,
        weatherForecast TEXT,
        altitude REAL
      )
    ''');
  }




  Future<int> insertHike(Hike hike) async {
    final db = await database;
    return await db.insert('hikes', hike.toMap());
  }


  Future<List<Hike>> getAllHikes() async {
    final db = await database;
    final maps = await db.query('hikes');
    return maps.map((map) => Hike.fromMap(map)).toList();
  }


  Future<Hike?> getHikeById(int id) async {
    final db = await database;
    final maps = await db.query(
      'hikes',
      where: 'hikeId = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Hike.fromMap(maps.first);
    }
    return null;
  }


  Future<int> updateHike(Hike hike) async {
    final db = await database;
    return await db.update(
      'hikes',
      hike.toMap(),
      where: 'hikeId = ?',
      whereArgs: [hike.hikeId],
    );
  }


  Future<int> deleteHike(int id) async {
    final db = await database;
    return await db.delete(
      'hikes',
      where: 'hikeId = ?',
      whereArgs: [id],
    );
  }


  Future<void> deleteAllHikes() async {
    final db = await database;
    await db.delete('hikes');
  }
}