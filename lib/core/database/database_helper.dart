import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Singleton instance
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;

  DatabaseHelper._internal();

  // Get database instance
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize database
  Future<Database> _initDatabase() async {
    final dbDirectory = await getDatabasesPath();

    final dbPath = join(dbDirectory, 'codeal_local.db');

    return await openDatabase(dbPath, version: 1, onCreate: _createDatabase);
  }

  // Create SQL tables
  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE saved_promotions (
        promotion_id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        seller_id TEXT NOT NULL DEFAULT '',
        description TEXT NOT NULL DEFAULT '',
        category TEXT NOT NULL DEFAULT '',
        condition TEXT NOT NULL DEFAULT '',
        image TEXT NOT NULL DEFAULT '',
        seller TEXT NOT NULL DEFAULT '',
        city TEXT NOT NULL DEFAULT '',
        wilaya TEXT,
        delivery TEXT NOT NULL DEFAULT '',
        base_price REAL NOT NULL,
        saved_at TEXT NOT NULL,

        PRIMARY KEY (user_id, promotion_id)
      )
    ''');
  }
}
