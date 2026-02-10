import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  // Database Configuration
  static const String _databaseName = 'dose_app.db';
  static const int _databaseVersion = 1;

  // Table Names
  static const String tableMedicines = 'medicines';
  static const String tableReminders = 'reminders';
  static const String tableHistory = 'intake_history';

  // Get Database Instance
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialize Database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Create Tables
  Future<void> _onCreate(Database db, int version) async {
    // Create Medicines Table
    await db.execute('''
      CREATE TABLE $tableMedicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        type TEXT NOT NULL,
        frequency TEXT NOT NULL,
        specificDays TEXT,
        intervalDays INTEGER,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        reminderTimes TEXT NOT NULL,
        instructions TEXT,
        isActive INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');

    // Create Reminders Table
    await db.execute('''
      CREATE TABLE $tableReminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        scheduledTime TEXT NOT NULL,
        isTaken INTEGER NOT NULL DEFAULT 0,
        isSkipped INTEGER NOT NULL DEFAULT 0,
        takenAt TEXT,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (medicineId) REFERENCES $tableMedicines (id) ON DELETE CASCADE
      )
    ''');

    // Create Intake History Table
    await db.execute('''
      CREATE TABLE $tableHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicineId INTEGER NOT NULL,
        reminderId INTEGER NOT NULL,
        scheduledTime TEXT NOT NULL,
        actualTime TEXT NOT NULL,
        wasTaken INTEGER NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (medicineId) REFERENCES $tableMedicines (id) ON DELETE CASCADE,
        FOREIGN KEY (reminderId) REFERENCES $tableReminders (id) ON DELETE CASCADE
      )
    ''');

    // Create Indexes
    await db.execute('''
      CREATE INDEX idx_medicines_active ON $tableMedicines(isActive)
    ''');

    await db.execute('''
      CREATE INDEX idx_reminders_medicine ON $tableReminders(medicineId)
    ''');

    await db.execute('''
      CREATE INDEX idx_reminders_scheduled ON $tableReminders(scheduledTime)
    ''');

    await db.execute('''
      CREATE INDEX idx_history_medicine ON $tableHistory(medicineId)
    ''');

    await db.execute('''
      CREATE INDEX idx_history_date ON $tableHistory(scheduledTime)
    ''');
  }

  // Upgrade Database
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades here
    if (oldVersion < 2) {
      // Example: Add new column in version 2
      // await db.execute('ALTER TABLE $tableMedicines ADD COLUMN newColumn TEXT');
    }
  }

  // Close Database
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  // Delete Database
  Future<void> deleteDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    await deleteDatabase(path);
    _database = null;
  }

  // Clear All Data
  Future<void> clearAllData() async {
    final db = await database;
    await db.delete(tableMedicines);
    await db.delete(tableReminders);
    await db.delete(tableHistory);
  }

  // Get Database Size
  Future<int> getDatabaseSize() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    final file = await databaseFactory.openDatabase(path);
    final size = await file.getVersion();
    await file.close();
    return size;
  }
}