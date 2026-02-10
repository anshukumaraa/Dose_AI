import '../models/reminder_model.dart';
import 'database_helper.dart';

class ReminderDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Insert reminder
  Future<int> insertReminder(ReminderModel reminder) async {
    final db = await _dbHelper.database;
    return await db.insert('reminders', reminder.toMap());
  }

  // Update reminder
  Future<int> updateReminder(ReminderModel reminder) async {
    final db = await _dbHelper.database;
    return await db.update(
      'reminders',
      reminder.toMap(),
      where: 'id = ?',
      whereArgs: [reminder.id],
    );
  }

  // Delete reminder
  Future<int> deleteReminder(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Delete reminders by medicine ID
  Future<int> deleteRemindersByMedicineId(int medicineId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'reminders',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
    );
  }

  // Get reminder by ID
  Future<ReminderModel?> getReminderById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reminders',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return ReminderModel.fromMap(maps.first);
    }
    return null;
  }

  // Get reminders by medicine ID
  Future<List<ReminderModel>> getRemindersByMedicineId(int medicineId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'reminders',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'scheduledTime ASC',
    );

    return maps.map((map) => ReminderModel.fromMap(map)).toList();
  }

  // Get reminders for a specific date
  Future<List<ReminderModel>> getRemindersForDate(DateTime date) async {
    final db = await _dbHelper.database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'reminders',
      where: 'scheduledTime >= ? AND scheduledTime < ?',
      whereArgs: [startOfDay.toIso8601String(), endOfDay.toIso8601String()],
      orderBy: 'scheduledTime ASC',
    );

    return maps.map((map) => ReminderModel.fromMap(map)).toList();
  }

  // Get upcoming reminders
  Future<List<ReminderModel>> getUpcomingReminders() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();

    final maps = await db.query(
      'reminders',
      where: 'scheduledTime >= ? AND isTaken = ? AND isSkipped = ?',
      whereArgs: [now.toIso8601String(), 0, 0],
      orderBy: 'scheduledTime ASC',
      limit: 50,
    );

    return maps.map((map) => ReminderModel.fromMap(map)).toList();
  }

  // Get overdue reminders
  Future<List<ReminderModel>> getOverdueReminders() async {
    final db = await _dbHelper.database;
    final now = DateTime.now();

    final maps = await db.query(
      'reminders',
      where: 'scheduledTime < ? AND isTaken = ? AND isSkipped = ?',
      whereArgs: [now.toIso8601String(), 0, 0],
      orderBy: 'scheduledTime DESC',
      limit: 50,
    );

    return maps.map((map) => ReminderModel.fromMap(map)).toList();
  }

  // Mark reminder as taken
  Future<int> markAsTaken(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'reminders',
      {
        'isTaken': 1,
        'takenAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Mark reminder as skipped
  Future<int> markAsSkipped(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'reminders',
      {'isSkipped': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get statistics
  Future<Map<String, int>> getStatistics(DateTime startDate, DateTime endDate) async {
    final db = await _dbHelper.database;

    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM reminders WHERE scheduledTime >= ? AND scheduledTime <= ?',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );

    final takenResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM reminders WHERE scheduledTime >= ? AND scheduledTime <= ? AND isTaken = 1',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );

    final missedResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM reminders WHERE scheduledTime >= ? AND scheduledTime <= ? AND scheduledTime < ? AND isTaken = 0 AND isSkipped = 0',
      [startDate.toIso8601String(), endDate.toIso8601String(), DateTime.now().toIso8601String()],
    );

    final total = totalResult.first['count'] as int;
    final taken = takenResult.first['count'] as int;
    final missed = missedResult.first['count'] as int;

    return {
      'total': total,
      'taken': taken,
      'missed': missed,
      'pending': total - taken - missed,
    };
  }
}