import '../models/intake_history_model.dart';
import 'database_helper.dart';

class HistoryDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Insert history record
  Future<int> insert(IntakeHistoryModel history) async {
    final db = await _dbHelper.database;
    return await db.insert('intake_history', history.toMap());
  }

  // Get history for a date range
  Future<List<IntakeHistoryModel>> getHistoryForDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'intake_history',
      where: 'scheduledTime >= ? AND scheduledTime <= ?',
      whereArgs: [startDate.toIso8601String(), endDate.toIso8601String()],
      orderBy: 'scheduledTime DESC',
    );

    return maps.map((map) => IntakeHistoryModel.fromMap(map)).toList();
  }

  // Get history by medicine ID
  Future<List<IntakeHistoryModel>> getHistoryByMedicineId(int medicineId) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'intake_history',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
      orderBy: 'scheduledTime DESC',
    );

    return maps.map((map) => IntakeHistoryModel.fromMap(map)).toList();
  }

  // Get statistics
  Future<Map<String, dynamic>> getStatistics(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await _dbHelper.database;

    final totalResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM intake_history WHERE scheduledTime >= ? AND scheduledTime <= ?',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );

    final takenResult = await db.rawQuery(
      'SELECT COUNT(*) as count FROM intake_history WHERE scheduledTime >= ? AND scheduledTime <= ? AND wasTaken = 1',
      [startDate.toIso8601String(), endDate.toIso8601String()],
    );

    final total = totalResult.first['count'] as int;
    final taken = takenResult.first['count'] as int;
    final missed = total - taken;

    final adherenceRate = total > 0 ? (taken / total) * 100 : 0.0;

    return {
      'total': total,
      'taken': taken,
      'missed': missed,
      'adherenceRate': adherenceRate,
    };
  }

  // Delete history by medicine ID
  Future<int> deleteByMedicineId(int medicineId) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'intake_history',
      where: 'medicineId = ?',
      whereArgs: [medicineId],
    );
  }

  // Delete all history
  Future<int> deleteAll() async {
    final db = await _dbHelper.database;
    return await db.delete('intake_history');
  }
}