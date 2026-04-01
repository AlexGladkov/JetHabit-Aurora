import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:scoped_model/scoped_model.dart';
import 'package:sqflite/sqflite.dart';

class DbProvider extends Model {
  static Database? _database;

  Future<Database> get database async {
    return _database ??= await _initDb();
  }

  Future<Database> _initDb() async {
    final dir = await getApplicationSupportDirectory();
    final path = p.join(dir.path, 'jethabit.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE HabitEntity (
        id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        isGood INTEGER NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        daysToCheck TEXT NOT NULL,
        type TEXT NOT NULL DEFAULT 'regular',
        measurement TEXT NOT NULL DEFAULT 'kilograms',
        projectId TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE DailyEntity (
        id TEXT PRIMARY KEY NOT NULL,
        habitId TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isChecked INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE TrackerEntity (
        id TEXT PRIMARY KEY NOT NULL,
        habitId TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        value REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE UserProfile (
        id INTEGER PRIMARY KEY NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phoneNumber TEXT NOT NULL,
        avatarUri TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ProjectEntity (
        id TEXT PRIMARY KEY NOT NULL,
        title TEXT NOT NULL,
        colorHex TEXT NOT NULL
      )
    ''');
  }
}
