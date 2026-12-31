import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Quản lý khởi tạo SQLite, Schema & Indexes chuẩn hóa theo
/// `docs/contracts/database-schema.md`.
class AppDatabase {
  static const String databaseName = 'expiry_eye.db';
  static const int schemaVersion = 1;

  static const String tableFoodItems = 'food_items';
  static const String tableReminders = 'reminders';

  Database? _database;
  final String? _customPath;
  final DatabaseFactory? _databaseFactory;

  AppDatabase({
    this._customPath,
    this._databaseFactory,
  });

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final dbFactory = _databaseFactory ?? databaseFactory;
    final String dbPath;
    if (_customPath != null) {
      dbPath = _customPath;
    } else {
      final basePath = await dbFactory.getDatabasesPath();
      dbPath = p.join(basePath, databaseName);
    }

    return dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: schemaVersion,
        onConfigure: (db) async {
          // Bắt buộc bật khóa ngoại để ON DELETE CASCADE hoạt động trên SQLite
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (db, version) async {
          await _createSchema(db);
        },
      ),
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE $tableFoodItems (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        photo_path TEXT,
        expiry_date INTEGER NOT NULL,
        quantity REAL NOT NULL DEFAULT 1.0,
        unit TEXT NOT NULL DEFAULT 'món',
        storage_location TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        ocr_confidence REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableReminders (
        id TEXT PRIMARY KEY,
        food_item_id TEXT NOT NULL,
        notify_at INTEGER NOT NULL,
        sent_at INTEGER,
        FOREIGN KEY (food_item_id) REFERENCES $tableFoodItems(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_food_items_expiry ON $tableFoodItems(status, expiry_date ASC)',
    );
    await db.execute(
      'CREATE INDEX idx_reminders_food_id ON $tableReminders(food_item_id)',
    );
  }

  Future<void> close() async {
    final db = _database;
    if (db != null && db.isOpen) {
      await db.close();
      _database = null;
    }
  }
}
