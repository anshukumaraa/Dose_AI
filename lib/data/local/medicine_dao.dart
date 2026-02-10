import '../models/medicine_model.dart';
import 'database_helper.dart';

class MedicineDao {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // Insert medicine
  Future<int> insertMedicine(MedicineModel medicine) async {
    final db = await _dbHelper.database;
    return await db.insert('medicines', medicine.toMap());
  }

  // Update medicine
  Future<int> updateMedicine(MedicineModel medicine) async {
    final db = await _dbHelper.database;
    return await db.update(
      'medicines',
      medicine.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
  }

  // Delete medicine
  Future<int> deleteMedicine(int id) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get medicine by ID
  Future<MedicineModel?> getMedicineById(int id) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'medicines',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return MedicineModel.fromMap(maps.first);
    }
    return null;
  }

  // Get all active medicines
  Future<List<MedicineModel>> getActiveMedicines() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'medicines',
      where: 'isActive = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );

    return maps.map((map) => MedicineModel.fromMap(map)).toList();
  }

  // Get medicines for a specific date
  Future<List<MedicineModel>> getMedicinesForDate(DateTime date) async {
    final db = await _dbHelper.database;
    final dateStr = date.toIso8601String().split('T')[0];

    final maps = await db.query(
      'medicines',
      where: 'isActive = ? AND startDate <= ? AND endDate >= ?',
      whereArgs: [1, dateStr, dateStr],
      orderBy: 'name ASC',
    );

    final medicines = maps.map((map) => MedicineModel.fromMap(map)).toList();
    
    // Filter by frequency
    return medicines.where((medicine) => medicine.shouldTakeToday(date)).toList();
  }

  // Search medicines
  Future<List<MedicineModel>> searchMedicines(String query) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'medicines',
      where: 'name LIKE ? AND isActive = ?',
      whereArgs: ['%$query%', 1],
      orderBy: 'name ASC',
    );

    return maps.map((map) => MedicineModel.fromMap(map)).toList();
  }

  // Activate medicine
  Future<int> activateMedicine(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'medicines',
      {'isActive': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Deactivate medicine
  Future<int> deactivateMedicine(int id) async {
    final db = await _dbHelper.database;
    return await db.update(
      'medicines',
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Get all medicines (active and inactive)
  Future<List<MedicineModel>> getAllMedicines() async {
    final db = await _dbHelper.database;
    final maps = await db.query('medicines', orderBy: 'name ASC');
    return maps.map((map) => MedicineModel.fromMap(map)).toList();
  }
}